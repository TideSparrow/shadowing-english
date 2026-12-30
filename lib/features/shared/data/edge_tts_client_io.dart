import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';

import 'edge_tts_client.dart';
import 'edge_tts_drm.dart';

const String _edgeWssBaseUrl =
    'wss://speech.platform.bing.com/consumer/speech/synthesize/readaloud/edge/v1'
    '?TrustedClientToken=${EdgeTtsDrm.trustedClientToken}';
const int _maxCacheBytes = 50 * 1024 * 1024;
const int _maxCacheFiles = 500;
const List<String> _weekdays = <String>[
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];
const List<String> _months = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

class IoEdgeTtsClient implements EdgeTtsClient {
  IoEdgeTtsClient({
    Future<Directory> Function()? cacheDirectoryProvider,
  }) : _cacheDirectoryProvider = cacheDirectoryProvider;

  final Future<Directory> Function()? _cacheDirectoryProvider;
  final Map<String, Future<File>> _inFlight = <String, Future<File>>{};
  Player? _player;
  StreamSubscription<bool>? _completedSubscription;
  StreamSubscription<String>? _errorSubscription;
  Completer<void>? _activePlayback;
  int _playbackSession = 0;

  @override
  bool get isSupported => true;

  @override
  Future<void> speak(
    String text, {
    required String voice,
    required double rate,
    Duration speechTimeout = const Duration(seconds: 10),
    void Function()? onPlaybackStart,
  }) async {
    final String normalized = text.trim();
    if (normalized.isEmpty) return;

    final int session = ++_playbackSession;
    await _stopActivePlayback();
    if (session != _playbackSession) return;

    final File audioFile = await _getOrSynthesize(
      text: normalized,
      voice: voice,
      rate: rate,
      timeout: speechTimeout,
    );
    if (session != _playbackSession) return;

    await _playFile(
      audioFile,
      session: session,
      timeout: speechTimeout,
      onPlaybackStart: onPlaybackStart,
    );
  }

  @override
  Future<void> prefetch(
    String text, {
    required String voice,
    required double rate,
  }) async {
    final String normalized = text.trim();
    if (normalized.isEmpty) return;
    try {
      await _getOrSynthesize(
        text: normalized,
        voice: voice,
        rate: rate,
        timeout: const Duration(seconds: 8),
      );
    } catch (_) {
      // Prefetch is best-effort and must never surface errors.
    }
  }

  @override
  Future<void> stop() async {
    _playbackSession++;
    await _stopActivePlayback();
  }

  @override
  Future<EdgeTtsCacheStats> getCacheStats() async {
    final Directory dir = await _cacheDir();
    if (!dir.existsSync()) return EdgeTtsCacheStats.empty;
    int count = 0;
    int totalBytes = 0;
    await for (final FileSystemEntity entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.mp3')) {
        try {
          totalBytes += await entity.length();
          count++;
        } catch (_) {}
      }
    }
    return EdgeTtsCacheStats(fileCount: count, totalBytes: totalBytes);
  }

  @override
  Future<void> clearCache() async {
    final Directory dir = await _cacheDir();
    if (!dir.existsSync()) return;
    await for (final FileSystemEntity entity in dir.list()) {
      if (entity is File && entity.path.endsWith('.mp3')) {
        try {
          await entity.delete();
        } catch (_) {}
      }
    }
  }

  @override
  Future<void> dispose() async {
    _playbackSession++;
    await _stopActivePlayback();
    await _completedSubscription?.cancel();
    _completedSubscription = null;
    await _errorSubscription?.cancel();
    _errorSubscription = null;
    final Player? player = _player;
    _player = null;
    await player?.dispose();
  }

  Future<Directory> _cacheDir() async {
    final Directory base = _cacheDirectoryProvider != null
        ? await _cacheDirectoryProvider()
        : await getTemporaryDirectory();
    final Directory dir = Directory('${base.path}/edge_tts_cache');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _formatRate(double rate) {
    final int percent = ((rate - 1.0) * 100).round().clamp(-50, 200);
    return percent >= 0 ? '+$percent%' : '$percent%';
  }

  Future<File> _getOrSynthesize({
    required String text,
    required String voice,
    required double rate,
    required Duration timeout,
  }) async {
    final String rateParam = _formatRate(rate);
    final String key = sha256
        .convert(utf8.encode('$voice|$rateParam|$text'))
        .toString();
    final Directory dir = await _cacheDir();
    final File cached = File('${dir.path}/$key.mp3');
    if (cached.existsSync()) {
      final int length = await cached.length();
      if (length > 0) {
        unawaited(
          cached.setLastModified(DateTime.now()).catchError((Object _) => cached),
        );
        return cached;
      }
    }

    final Future<File>? existing = _inFlight[key];
    if (existing != null) return existing;

    final Future<File> job = _synthesizeToFile(
      target: cached,
      text: text,
      voice: voice,
      rateParam: rateParam,
      timeout: timeout,
    );
    _inFlight[key] = job;
    try {
      final File file = await job;
      unawaited(_pruneCacheIfNeeded(dir));
      return file;
    } finally {
      if (identical(_inFlight[key], job)) {
        _inFlight.remove(key)?.ignore();
      }
    }
  }

  Future<File> _synthesizeToFile({
    required File target,
    required String text,
    required String voice,
    required String rateParam,
    required Duration timeout,
  }) async {
    final Uint8List audioBytes = await _synthesizeMp3(
      text: text,
      voice: voice,
      rateParam: rateParam,
      timeout: timeout,
    );
    final File temp = File(
      '${target.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    try {
      await temp.writeAsBytes(audioBytes, flush: true);
      return await temp.rename(target.path);
    } catch (_) {
      if (temp.existsSync()) {
        try {
          await temp.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }

  Future<Uint8List> _synthesizeMp3({
    required String text,
    required String voice,
    required String rateParam,
    required Duration timeout,
  }) async {
    final DateTime deadline = DateTime.now().add(timeout);
    Object? lastError;
    StackTrace? lastStackTrace;
    for (int attempt = 0; attempt < 2; attempt++) {
      final Duration remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        break;
      }
      try {
        return await _synthesizeMp3Once(
          text: text,
          voice: voice,
          rateParam: rateParam,
          timeout: remaining,
        );
      } catch (error, stackTrace) {
        lastError = error;
        lastStackTrace = stackTrace;
        if (attempt == 0 &&
            deadline.difference(DateTime.now()) >
                const Duration(milliseconds: 500)) {
          continue;
        }
        rethrow;
      }
    }
    if (lastError != null && lastStackTrace != null) {
      Error.throwWithStackTrace(lastError, lastStackTrace);
    }
    throw TimeoutException('Edge TTS synthesis timed out.', timeout);
  }

  Future<Uint8List> _synthesizeMp3Once({
    required String text,
    required String voice,
    required String rateParam,
    required Duration timeout,
  }) async {
    final String connectionId = EdgeTtsDrm.generateConnectionId();
    final String url =
        '$_edgeWssBaseUrl&ConnectionId=$connectionId'
        '&Sec-MS-GEC=${EdgeTtsDrm.generateSecMsGecV2()}'
        '&Sec-MS-GEC-Version=${EdgeTtsDrm.secMsGecVersion}';
    final HttpClient httpClient = HttpClient()
      ..userAgent =
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/${EdgeTtsDrm.chromiumMajorVersion}.0.0.0 '
          'Safari/537.36 Edg/${EdgeTtsDrm.chromiumMajorVersion}.0.0.0';
    final Map<String, dynamic> headers = <String, dynamic>{
      'Pragma': 'no-cache',
      'Cache-Control': 'no-cache',
      'Origin': 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
      'Accept-Encoding': 'gzip, deflate, br',
      'Accept-Language': 'en-US,en;q=0.9',
      'Cookie': 'muid=${EdgeTtsDrm.generateMuid()};',
    };

    WebSocket? socket;
    final BytesBuilder audioBuffer = BytesBuilder(copy: false);
    final Completer<Uint8List> completer = Completer<Uint8List>();
    StreamSubscription<dynamic>? subscription;

    try {
      socket = await WebSocket.connect(
        url,
        headers: headers,
        customClient: httpClient,
      ).timeout(timeout);
      subscription = socket.listen(
        (dynamic event) {
          if (event is String) {
            if (event.contains('Path:turn.end')) {
              if (!completer.isCompleted) {
                completer.complete(audioBuffer.takeBytes());
              }
            }
          } else if (event is List<int>) {
            final Uint8List bytes = event is Uint8List
                ? event
                : Uint8List.fromList(event);
            if (bytes.length < 2) return;
            final int headerLength = (bytes[0] << 8) | bytes[1];
            final int payloadStart = 2 + headerLength;
            if (payloadStart > bytes.length) return;
            final String frameHeader = utf8.decode(
              bytes.sublist(2, payloadStart),
              allowMalformed: true,
            );
            if (frameHeader.contains('Path:audio')) {
              audioBuffer.add(bytes.sublist(payloadStart));
            }
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
        },
        onDone: () {
          if (!completer.isCompleted) {
            final Uint8List bytes = audioBuffer.takeBytes();
            if (bytes.isNotEmpty) {
              completer.complete(bytes);
            } else {
              completer.completeError(
                const SocketException('Edge TTS closed before sending audio.'),
              );
            }
          }
        },
        cancelOnError: true,
      );

      final String timestamp = _edgeDateString();
      socket.add(
        'X-Timestamp:$timestamp\r\n'
        'Content-Type:application/json; charset=utf-8\r\n'
        'Path:speech.config\r\n\r\n'
        '{"context":{"synthesis":{"audio":{"metadataoptions":'
        '{"sentenceBoundaryEnabled":"false","wordBoundaryEnabled":"false"},'
        '"outputFormat":"audio-24khz-48kbitrate-mono-mp3"}}}}\r\n',
      );

      final String requestId = EdgeTtsDrm.generateConnectionId();
      final String escaped = _escapeXml(_sanitizeText(text));
      final String ssml =
          "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='en-US'><voice name='$voice'><prosody pitch='+0Hz' rate='$rateParam' volume='+0%'>$escaped</prosody></voice></speak>";
      socket.add(
        'X-RequestId:$requestId\r\n'
        'Content-Type:application/ssml+xml\r\n'
        'X-Timestamp:${timestamp}Z\r\n'
        'Path:ssml\r\n\r\n'
        '$ssml',
      );

      final Uint8List result = await completer.future.timeout(timeout);
      if (result.isEmpty) {
        throw const FormatException('Edge TTS returned empty audio.');
      }
      return result;
    } finally {
      await subscription?.cancel();
      await socket?.close();
      httpClient.close(force: true);
    }
  }

  Future<void> _playFile(
    File file, {
    required int session,
    required Duration timeout,
    void Function()? onPlaybackStart,
  }) async {
    final Player player = _ensurePlayer();
    await player.open(Media(Uri.file(file.path).toString()), play: false);
    if (session != _playbackSession) {
      await player.stop();
      return;
    }

    final Completer<void> completer = Completer<void>();
    _activePlayback = completer;
    await player.play();
    if (session != _playbackSession) {
      await player.stop();
      _completeActivePlayback();
      return;
    }
    onPlaybackStart?.call();

    try {
      await completer.future.timeout(
        timeout + const Duration(seconds: 45),
      );
    } on TimeoutException {
      await player.stop();
      rethrow;
    } finally {
      if (identical(_activePlayback, completer)) {
        _activePlayback = null;
      }
    }
  }

  Player _ensurePlayer() {
    final Player? existing = _player;
    if (existing != null) return existing;
    final Player player = Player();
    _player = player;
    _completedSubscription = player.stream.completed.listen((bool completed) {
      if (completed) {
        _completeActivePlayback();
      }
    });
    _errorSubscription = player.stream.error.listen((String message) {
      if (message.trim().isNotEmpty) {
        _failActivePlayback(FileSystemException(message));
      }
    });
    return player;
  }

  Future<void> _stopActivePlayback() async {
    _completeActivePlayback();
    final Player? player = _player;
    if (player != null) {
      try {
        await player.stop();
      } catch (_) {}
    }
  }

  void _completeActivePlayback() {
    final Completer<void>? completer = _activePlayback;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  void _failActivePlayback(Object error) {
    final Completer<void>? completer = _activePlayback;
    if (completer != null && !completer.isCompleted) {
      completer.completeError(error);
    }
  }

  Future<void> _pruneCacheIfNeeded(Directory dir) async {
    try {
      final List<(File, FileStat)> files = <(File, FileStat)>[];
      int totalBytes = 0;
      await for (final FileSystemEntity entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.mp3')) {
          final FileStat stat = entity.statSync();
          totalBytes += stat.size;
          files.add((entity, stat));
        }
      }
      if (files.length <= _maxCacheFiles && totalBytes <= _maxCacheBytes) {
        return;
      }
      files.sort(
        ((File, FileStat) a, (File, FileStat) b) =>
            a.$2.modified.compareTo(b.$2.modified),
      );
      int count = files.length;
      for (final (File file, FileStat stat) in files) {
        if (count <= _maxCacheFiles && totalBytes <= _maxCacheBytes) break;
        try {
          await file.delete();
          totalBytes -= stat.size;
          count--;
        } catch (_) {}
      }
    } catch (_) {}
  }

  static String _edgeDateString() {
    final DateTime now = DateTime.now().toUtc();
    final String wd = _weekdays[now.weekday - 1];
    final String mon = _months[now.month - 1];
    final String day = now.day.toString().padLeft(2, '0');
    final String hh = now.hour.toString().padLeft(2, '0');
    final String mm = now.minute.toString().padLeft(2, '0');
    final String ss = now.second.toString().padLeft(2, '0');
    return '$wd $mon $day ${now.year} $hh:$mm:$ss GMT+0000 (Coordinated Universal Time)';
  }

  static String _sanitizeText(String input) {
    final StringBuffer out = StringBuffer();
    for (final int code in input.runes) {
      if ((code >= 0x00 && code <= 0x08) ||
          (code >= 0x0B && code <= 0x0C) ||
          (code >= 0x0E && code <= 0x1F)) {
        out.write(' ');
      } else {
        out.writeCharCode(code);
      }
    }
    return out.toString();
  }

  static String _escapeXml(String input) {
    return input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}

EdgeTtsClient createEdgeTtsClient() => IoEdgeTtsClient();
