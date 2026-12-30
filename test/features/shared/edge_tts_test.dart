import 'dart:convert';
import 'dart:io';

import 'package:common_learn_english/features/lessons/domain/intensive_lesson.dart';
import 'package:common_learn_english/features/lessons/presentation/lesson_narrator.dart';
import 'package:common_learn_english/features/settings/presentation/settings_provider.dart';
import 'package:common_learn_english/features/settings/presentation/settings_screen.dart';
import 'package:common_learn_english/features/settings/presentation/widgets/edge_tts_upgrade_dialog.dart';
import 'package:common_learn_english/features/shared/data/edge_tts_drm.dart';
import 'package:common_learn_english/features/shared/data/word_pronunciation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:riverpod/src/framework.dart' show Override;

class _FakeEdgeTtsClient implements EdgeTtsClient {
  _FakeEdgeTtsClient({
    this.supported = true,
    this.shouldFailSpeak = false,
  });

  final bool supported;
  final bool shouldFailSpeak;
  final List<(String, String, double)> spoken = <(String, String, double)>[];
  final List<(String, String, double)> prefetched =
      <(String, String, double)>[];
  int stopCount = 0;
  int clearCount = 0;
  int cachedFiles = 0;
  int cachedBytes = 0;

  @override
  bool get isSupported => supported;

  @override
  Future<void> speak(
    String text, {
    required String voice,
    required double rate,
    Duration speechTimeout = const Duration(seconds: 10),
    void Function()? onPlaybackStart,
  }) async {
    spoken.add((text, voice, rate));
    if (shouldFailSpeak) {
      throw const SocketException('network offline');
    }
    onPlaybackStart?.call();
    cachedFiles++;
    cachedBytes += 2048;
  }

  @override
  Future<void> prefetch(
    String text, {
    required String voice,
    required double rate,
  }) async {
    prefetched.add((text, voice, rate));
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<EdgeTtsCacheStats> getCacheStats() async =>
      EdgeTtsCacheStats(fileCount: cachedFiles, totalBytes: cachedBytes);

  @override
  Future<void> clearCache() async {
    clearCount++;
    cachedFiles = 0;
    cachedBytes = 0;
  }

  @override
  Future<void> dispose() async {}
}

class _RecordingLocalTtsClient extends WordPronunciationTtsClient {
  final List<(String, String, String, String, double)> calls =
      <(String, String, String, String, double)>[];
  int stopCount = 0;

  @override
  Future<void> speakText(
    String text, {
    String language = 'en-US',
    String engine = '',
    String voice = '',
    double rate = 0.75,
    Duration speechTimeout = const Duration(seconds: 8),
  }) async {
    calls.add((text, language, engine, voice, rate));
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('EdgeTtsDrm', () {
    test('generates deterministic v2 token in <16 hex>-<64 hex> format', () {
      final String tokenA = EdgeTtsDrm.generateSecMsGecV2(
        unixTimestamp: 1735500000,
      );
      final String tokenB = EdgeTtsDrm.generateSecMsGecV2(
        unixTimestamp: 1735500299,
      );
      expect(tokenA, equals(tokenB));
      expect(
        RegExp(r'^[0-9A-F]{16}-[0-9A-F]{64}$').hasMatch(tokenA),
        isTrue,
      );
    });
  });

  group('WordPronunciationService dual-engine routing', () {
    test('routes English and Chinese to Edge neural voices when selected', () async {
      final _FakeEdgeTtsClient edge = _FakeEdgeTtsClient();
      final _RecordingLocalTtsClient local = _RecordingLocalTtsClient();
      final WordPronunciationService service = WordPronunciationService(
        selectedEngine: edgeTtsEngineId,
        selectedVoice: 'en-GB-SoniaNeural',
        selectedChineseVoice: 'zh-CN-YunxiNeural',
        selectedRate: 0.9,
        edgeClient: edge,
        ttsClient: local,
      );

      await service.speak('Hello world');
      await service.speak('你好世界', language: 'zh-CN');
      await service.prefetch('Next line');

      expect(edge.spoken, <(String, String, double)>[
        ('Hello world', 'en-GB-SoniaNeural', 0.9),
        ('你好世界', 'zh-CN-YunxiNeural', 0.9),
      ]);
      expect(edge.prefetched, <(String, String, double)>[
        ('Next line', 'en-GB-SoniaNeural', 0.9),
      ]);
      expect(local.calls, isEmpty);
    });

    test('falls back to local TTS and fires callback when Edge fails', () async {
      final _FakeEdgeTtsClient edge = _FakeEdgeTtsClient(shouldFailSpeak: true);
      final _RecordingLocalTtsClient local = _RecordingLocalTtsClient();
      int fallbackCount = 0;
      final WordPronunciationService service = WordPronunciationService(
        selectedEngine: edgeTtsEngineId,
        selectedVoice: 'en-US-JennyNeural',
        onFallbackToLocal: () => fallbackCount++,
        edgeClient: edge,
        ttsClient: local,
      );

      await service.speak('Fallback test');

      expect(fallbackCount, 1);
      expect(local.calls, <(String, String, String, String, double)>[
        ('Fallback test', 'en-US', '', '', 0.75),
      ]);
    });

    test('throws when Edge fails and autoFallbackToLocal is false', () async {
      final _FakeEdgeTtsClient edge = _FakeEdgeTtsClient(shouldFailSpeak: true);
      final _RecordingLocalTtsClient local = _RecordingLocalTtsClient();
      final WordPronunciationService service = WordPronunciationService(
        selectedEngine: edgeTtsEngineId,
        autoFallbackToLocal: false,
        edgeClient: edge,
        ttsClient: local,
      );

      await expectLater(
        () => service.speak('Offline failure'),
        throwsA(isA<WordPronunciationException>()),
      );
      expect(local.calls, isEmpty);
    });
  });

  group('LearningSettingsNotifier Edge TTS migration', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('edge_tts_settings_test');
      Hive.init(tempDir.path);
      await Hive.openBox<String>('prefs');
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('fresh install defaults to Edge TTS without upgrade prompt', () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final LearningSettingsState state = container.read(
        learningSettingsProvider,
      );
      expect(state.ttsEngine, edgeTtsEngineId);
      expect(state.ttsVoice, defaultEdgeEnglishVoice);
      expect(state.ttsChineseVoice, defaultEdgeChineseVoice);
      expect(state.isUsingEdgeTts, isTrue);
      expect(state.shouldShowEdgeTtsUpgradePrompt, isFalse);
    });

    test('existing pre-Edge user keeps local TTS and sees upgrade prompt once', () async {
      final Box<String> box = Hive.box<String>('prefs');
      await box.put(
        'learning_settings_v1',
        jsonEncode(<String, Object?>{
          'subtitleMode': '双语',
          'ttsEngine': '',
          'ttsVoice': 'samantha',
          'ttsRate': 1.0,
        }),
      );

      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);

      final LearningSettingsState state = container.read(
        learningSettingsProvider,
      );
      expect(state.ttsEngine, '');
      expect(state.ttsVoice, 'samantha');
      expect(state.isUsingEdgeTts, isFalse);
      expect(state.shouldShowEdgeTtsUpgradePrompt, isTrue);

      container
          .read(learningSettingsProvider.notifier)
          .dismissEdgeTtsUpgradePrompt();
      expect(
        container.read(learningSettingsProvider).shouldShowEdgeTtsUpgradePrompt,
        isFalse,
      );
      expect(container.read(learningSettingsProvider).ttsEngine, '');
    });

    test('upgrade dialog allows switching to Edge TTS', () async {
      final Box<String> box = Hive.box<String>('prefs');
      await box.put(
        'learning_settings_v1',
        jsonEncode(<String, Object?>{'ttsEngine': '', 'ttsVoice': ''}),
      );
      final _FakeEdgeTtsClient fakeEdge = _FakeEdgeTtsClient();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          edgeTtsClientProvider.overrideWithValue(fakeEdge),
        ],
      );
      addTearDown(container.dispose);

      expect(
        container.read(learningSettingsProvider).shouldShowEdgeTtsUpgradePrompt,
        isTrue,
      );

      // Verify switchToEdgeTtsFromPrompt updates engine and clears prompt.
      container
          .read(learningSettingsProvider.notifier)
          .switchToEdgeTtsFromPrompt();
      final LearningSettingsState updated = container.read(
        learningSettingsProvider,
      );
      expect(updated.ttsEngine, edgeTtsEngineId);
      expect(updated.ttsVoice, defaultEdgeEnglishVoice);
      expect(updated.shouldShowEdgeTtsUpgradePrompt, isFalse);
    });
  });

  testWidgets('EdgeTtsUpgradeDialog renders comparison cards and switches', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final _FakeEdgeTtsClient fakeEdge = _FakeEdgeTtsClient();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        edgeTtsClientProvider.overrideWithValue(fakeEdge),
      ],
    );
    addTearDown(container.dispose);
    container.read(learningSettingsProvider.notifier).setTtsEngine('');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showEdgeTtsUpgradeDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('新增 Edge 神经语音，听感更接近真人'), findsOneWidget);
    expect(find.text('Edge 神经语音（在线）'), findsOneWidget);
    expect(find.text('系统本地语音（离线）'), findsOneWidget);

    await tester.tap(find.byKey(const Key('edge-tts-upgrade-preview')));
    await tester.pumpAndSettle();
    expect(fakeEdge.spoken, isNotEmpty);

    await tester.tap(find.byKey(const Key('edge-tts-upgrade-switch')));
    await tester.pumpAndSettle();

    expect(container.read(learningSettingsProvider).isUsingEdgeTts, isTrue);
  });

  testWidgets('EdgeTtsUpgradeDialog fits narrow mobile screens and can keep local', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final _FakeEdgeTtsClient fakeEdge = _FakeEdgeTtsClient();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        edgeTtsClientProvider.overrideWithValue(fakeEdge),
      ],
    );
    addTearDown(container.dispose);
    container.read(learningSettingsProvider.notifier).setTtsEngine('');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showEdgeTtsUpgradeDialog(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final Finder keepLocal = find.byKey(
      const Key('edge-tts-upgrade-keep-local'),
    );
    await tester.ensureVisible(keepLocal);
    await tester.tap(keepLocal);
    await tester.pumpAndSettle();

    expect(container.read(learningSettingsProvider).isUsingEdgeTts, isFalse);
    expect(
      container.read(learningSettingsProvider).shouldShowEdgeTtsUpgradePrompt,
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'SettingsScreen Edge TTS preview refreshes cache stats and clearCache works',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1366, 1024);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final _FakeEdgeTtsClient fakeEdge = _FakeEdgeTtsClient();
      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          edgeTtsClientProvider.overrideWithValue(fakeEdge),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Initially 0 cached files -> clear button disabled.
      expect(find.textContaining('0 B（约 0 条'), findsOneWidget);
      final Finder clearBtn = find.byKey(const Key('tts-clear-cache'));
      await tester.ensureVisible(clearBtn);
      expect(tester.widget<OutlinedButton>(clearBtn).onPressed, isNull);

      // Preview Chinese voice -> caches 1 file and refreshes stats row.
      final Finder zhPreview = find.byKey(
        const Key('tts-chinese-voice-preview'),
      );
      await tester.ensureVisible(zhPreview);
      await tester.tap(zhPreview);
      await tester.pumpAndSettle();

      expect(fakeEdge.spoken.length, 1);
      expect(fakeEdge.spoken.single.$2, defaultEdgeChineseVoice);
      expect(find.textContaining('2.0 KB（约 1 条'), findsOneWidget);

      // Clear cache button is now enabled and resets stats to 0.
      await tester.ensureVisible(clearBtn);
      expect(tester.widget<OutlinedButton>(clearBtn).onPressed, isNotNull);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      expect(fakeEdge.clearCount, 1);
      expect(find.textContaining('0 B（约 0 条'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  test('LessonNarrator prefetches next segment across cards', () async {
    final _FakeEdgeTtsClient fakeEdge = _FakeEdgeTtsClient();
    final _RecordingLocalTtsClient local = _RecordingLocalTtsClient();
    final WordPronunciationService service = WordPronunciationService(
      selectedEngine: edgeTtsEngineId,
      selectedVoice: defaultEdgeEnglishVoice,
      edgeClient: fakeEdge,
      ttsClient: local,
    );
    final IntensiveLesson lesson = IntensiveLesson(
      source: const LessonSource(
        episodeId: 'ep-1',
        courseTitle: 'Course',
        episodeTitle: 'Episode 1',
        startMs: 0,
        endMs: 3000,
        english: 'First line',
        context: '',
        boundaryLimited: false,
      ),
      meaning: '第一句',
      scene: '场景',
      createdAt: DateTime.utc(2026),
      cards: const <LessonCard>[
        LessonCard(
          kind: LessonCardKind.scene,
          focus: 'Card 1',
          explanation: 'Explanation',
          tip: 'Tip',
          examples: <LessonExample>[],
          speech: <LessonSpeech>[
            LessonSpeech(text: 'First line', language: 'en-US'),
            LessonSpeech(text: '中文讲解', language: 'zh-CN'),
          ],
        ),
        LessonCard(
          kind: LessonCardKind.usage,
          focus: 'Card 2',
          explanation: 'Explanation 2',
          tip: 'Tip 2',
          examples: <LessonExample>[],
          speech: <LessonSpeech>[
            LessonSpeech(text: 'Next card line', language: 'en-US'),
          ],
        ),
      ],
    );

    final LessonNarrator narrator = LessonNarrator(service: service);
    await narrator.play(
      lesson: lesson,
      fromCard: 0,
      onSegment: (_, _) {},
    );

    expect(
      fakeEdge.spoken.map(((String, String, double) e) => e.$1).toList(),
      <String>['First line', '中文讲解', 'Next card line'],
    );
    expect(
      fakeEdge.prefetched
          .map(((String, String, double) e) => (e.$1, e.$2))
          .toList(),
      <(String, String)>[
        ('中文讲解', defaultEdgeChineseVoice),
        ('Next card line', defaultEdgeEnglishVoice),
      ],
    );
  });

  test('TtsFallbackEventNotifier throttles rapid fallback events', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final TtsFallbackEventNotifier notifier = container.read(
      ttsFallbackEventProvider.notifier,
    );
    expect(container.read(ttsFallbackEventProvider), 0);
    notifier.notifyFallback();
    expect(container.read(ttsFallbackEventProvider), 1);
    notifier.notifyFallback();
    expect(container.read(ttsFallbackEventProvider), 1);
  });

  test('EdgeTtsCacheStats formats bytes, KB, and MB', () {
    expect(EdgeTtsCacheStats.empty.formattedSize, '0 B');
    expect(
      const EdgeTtsCacheStats(fileCount: 1, totalBytes: 512).formattedSize,
      '512 B',
    );
    expect(
      const EdgeTtsCacheStats(fileCount: 1, totalBytes: 2048).formattedSize,
      '2.0 KB',
    );
    expect(
      const EdgeTtsCacheStats(
        fileCount: 10,
        totalBytes: 3 * 1024 * 1024,
      ).formattedSize,
      '3.0 MB',
    );
  });
}
