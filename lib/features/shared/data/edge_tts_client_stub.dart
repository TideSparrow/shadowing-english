import 'edge_tts_client.dart';

class _StubEdgeTtsClient implements EdgeTtsClient {
  @override
  bool get isSupported => false;

  @override
  Future<void> speak(
    String text, {
    required String voice,
    required double rate,
    Duration speechTimeout = const Duration(seconds: 10),
    void Function()? onPlaybackStart,
  }) async {
    throw UnsupportedError('Edge TTS is not supported on this platform.');
  }

  @override
  Future<void> prefetch(
    String text, {
    required String voice,
    required double rate,
  }) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<EdgeTtsCacheStats> getCacheStats() async => EdgeTtsCacheStats.empty;

  @override
  Future<void> clearCache() async {}

  @override
  Future<void> dispose() async {}
}

EdgeTtsClient createEdgeTtsClient() => _StubEdgeTtsClient();
