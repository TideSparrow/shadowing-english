import 'edge_tts_client_stub.dart'
    if (dart.library.io) 'edge_tts_client_io.dart'
    as impl;

class EdgeTtsCacheStats {
  const EdgeTtsCacheStats({
    required this.fileCount,
    required this.totalBytes,
  });

  static const EdgeTtsCacheStats empty = EdgeTtsCacheStats(
    fileCount: 0,
    totalBytes: 0,
  );

  final int fileCount;
  final int totalBytes;

  String get formattedSize {
    if (totalBytes <= 0) return '0 B';
    if (totalBytes < 1024) return '$totalBytes B';
    if (totalBytes < 1024 * 1024) {
      return '${(totalBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(totalBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

abstract interface class EdgeTtsClient {
  bool get isSupported;

  Future<void> speak(
    String text, {
    required String voice,
    required double rate,
    Duration speechTimeout = const Duration(seconds: 10),
    void Function()? onPlaybackStart,
  });

  Future<void> prefetch(
    String text, {
    required String voice,
    required double rate,
  });

  Future<void> stop();

  Future<EdgeTtsCacheStats> getCacheStats();

  Future<void> clearCache();

  Future<void> dispose();
}

EdgeTtsClient createEdgeTtsClient() => impl.createEdgeTtsClient();
