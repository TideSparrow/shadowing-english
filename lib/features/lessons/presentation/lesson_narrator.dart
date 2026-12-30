import 'dart:async';

import '../../shared/data/word_pronunciation_service.dart';
import '../domain/intensive_lesson.dart';

/// One owned speech session. Invalidation happens before stopping native TTS,
/// so a late completion cannot start another sentence after close/navigation.
class LessonNarrator {
  LessonNarrator({required this.service});
  final WordPronunciationService service;
  int _session = 0;

  Future<void> play({
    required IntensiveLesson lesson,
    required int fromCard,
    required void Function(int card, int segment) onSegment,
    double Function()? rate,
    void Function()? onPlaybackStart,
  }) async {
    final int session = ++_session;
    bool notifiedStart = false;
    await service.stop();
    for (int card = fromCard; card < lesson.cards.length; card++) {
      final List<LessonSpeech> script = lesson.cards[card].speech;
      for (int segment = 0; segment < script.length; segment++) {
        if (_session != session) return;
        onSegment(card, segment);
        final double? currentRate = rate?.call();
        final LessonSpeech? next = _nextSegment(lesson, card, segment);
        if (next != null) {
          unawaited(
            service.prefetch(
              next.text,
              language: next.language,
              rate: currentRate,
            ),
          );
        }
        await service.speak(
          script[segment].text,
          language: script[segment].language,
          speechTimeout: const Duration(seconds: 60),
          rate: currentRate,
          onPlaybackStart: notifiedStart
              ? null
              : () {
                  if (_session != session || notifiedStart) return;
                  notifiedStart = true;
                  onPlaybackStart?.call();
                },
        );
      }
    }
  }

  LessonSpeech? _nextSegment(
    IntensiveLesson lesson,
    int card,
    int segment,
  ) {
    final List<LessonSpeech> current = lesson.cards[card].speech;
    if (segment + 1 < current.length) {
      return current[segment + 1];
    }
    for (int nextCard = card + 1; nextCard < lesson.cards.length; nextCard++) {
      final List<LessonSpeech> script = lesson.cards[nextCard].speech;
      if (script.isNotEmpty) return script.first;
    }
    return null;
  }

  Future<void> speakText({
    required String text,
    String language = 'en-US',
    double? rate,
    void Function()? onPlaybackStart,
  }) async {
    final int session = ++_session;
    await service.stop();
    if (_session != session) return;
    await service.speak(
      text,
      language: language,
      speechTimeout: const Duration(seconds: 30),
      rate: rate,
      onPlaybackStart: () {
        if (_session != session) return;
        onPlaybackStart?.call();
      },
    );
  }

  Future<void> prefetchText({
    required String text,
    String language = 'en-US',
    double? rate,
  }) => service.prefetch(text, language: language, rate: rate);

  Future<void> stop() {
    _session++;
    return service.stop();
  }
}
