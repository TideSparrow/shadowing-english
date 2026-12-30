import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/data/word_pronunciation_service.dart';
import '../../../shared/presentation/pad/app_design_tokens.dart';
import '../settings_provider.dart';

const String _edgePreviewSample =
    'Hello! I have three projects to finish today.';

Future<void> showEdgeTtsUpgradeDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) => const EdgeTtsUpgradeDialog(),
  );
}

class EdgeTtsUpgradeDialog extends ConsumerStatefulWidget {
  const EdgeTtsUpgradeDialog({super.key});

  @override
  ConsumerState<EdgeTtsUpgradeDialog> createState() =>
      _EdgeTtsUpgradeDialogState();
}

class _EdgeTtsUpgradeDialogState extends ConsumerState<EdgeTtsUpgradeDialog> {
  bool _previewing = false;
  int _previewVersion = 0;
  EdgeTtsClient? _previewClient;

  Future<void> _togglePreview() async {
    if (_previewing) {
      await _stopPreview();
      return;
    }
    final int version = ++_previewVersion;
    setState(() => _previewing = true);
    try {
      final EdgeTtsClient client = ref.read(edgeTtsClientProvider);
      _previewClient = client;
      final double rate = ref.read(learningSettingsProvider).ttsRate;
      await client.speak(
        _edgePreviewSample,
        voice: defaultEdgeEnglishVoice,
        rate: rate,
      );
    } catch (_) {
      if (mounted && version == _previewVersion) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('在线试听失败，请检查网络连接后重试。'),
          ),
        );
      }
    } finally {
      if (mounted && version == _previewVersion) {
        setState(() => _previewing = false);
      }
    }
  }

  Future<void> _stopPreview() async {
    _previewVersion++;
    final EdgeTtsClient? client = _previewClient;
    _previewClient = null;
    if (mounted && _previewing) {
      setState(() => _previewing = false);
    }
    try {
      await client?.stop();
    } catch (_) {}
  }

  @override
  void dispose() {
    _previewVersion++;
    final EdgeTtsClient? client = _previewClient;
    _previewClient = null;
    if (client != null) {
      unawaited(client.stop().catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 640;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: compact ? 16 : 32,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 20 : 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFE9F8EC),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.volume_up_rounded,
                      color: Color(0xFF0F7A43),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F8EC),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      '新版本语音升级',
                      style: TextStyle(
                        color: Color(0xFF0F7A43),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                '新增 Edge 神经语音，听感更接近真人',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2A24),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '为不影响你的原有使用习惯，当前仍为你保留「系统本地语音」。你可以先试听对比，随时自由切换。',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Color(0xFF5D6B63),
                ),
              ),
              const SizedBox(height: 20),
              if (compact)
                const Column(
                  children: <Widget>[
                    _EngineComparisonCard(
                      title: 'Edge 神经语音（在线）',
                      badge: '推荐 · 新安装默认',
                      highlighted: true,
                      points: <String>[
                        '真人质感神经语音，连读与语调更自然',
                        '多端统一标准美音 / 英音',
                        '本地自动缓存，重复点读零延迟',
                        '需要联网，断网自动回退本地语音',
                      ],
                    ),
                    SizedBox(height: 12),
                    _EngineComparisonCard(
                      title: '系统本地语音（离线）',
                      badge: '当前使用',
                      highlighted: false,
                      points: <String>[
                        '完全离线可用，不依赖网络',
                        '首次点击即刻零延迟发声',
                        '不请求外部在线语音服务',
                        '音质取决于设备自带语音包',
                      ],
                    ),
                  ],
                )
              else
                const IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Expanded(
                        child: _EngineComparisonCard(
                          title: 'Edge 神经语音（在线）',
                          badge: '推荐 · 新安装默认',
                          highlighted: true,
                          points: <String>[
                            '真人质感神经语音，连读与语调更自然',
                            '多端统一标准美音 / 英音',
                            '本地自动缓存，重复点读零延迟',
                            '需要联网，断网自动回退本地语音',
                          ],
                        ),
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: _EngineComparisonCard(
                          title: '系统本地语音（离线）',
                          badge: '当前使用',
                          highlighted: false,
                          points: <String>[
                            '完全离线可用，不依赖网络',
                            '首次点击即刻零延迟发声',
                            '不请求外部在线语音服务',
                            '音质取决于设备自带语音包',
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6F9F7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0EAE3)),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    const Text(
                      '试听示例：$_edgePreviewSample',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFF394940),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('edge-tts-upgrade-preview'),
                      onPressed: _togglePreview,
                      icon: Icon(
                        _previewing
                            ? Icons.stop_rounded
                            : Icons.volume_up_outlined,
                        size: 18,
                      ),
                      label: Text(_previewing ? '停止试听' : '试听 Edge 语音'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F7A43),
                        side: const BorderSide(color: Color(0xFFB9CDBE)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  OutlinedButton(
                    key: const Key('edge-tts-upgrade-keep-local'),
                    onPressed: () {
                      unawaited(_stopPreview());
                      ref
                          .read(learningSettingsProvider.notifier)
                          .dismissEdgeTtsUpgradePrompt();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(148, 46),
                      foregroundColor: const Color(0xFF3C4A42),
                      side: const BorderSide(color: Color(0xFFD0DBD3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      '暂时保持本地语音',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  FilledButton(
                    key: const Key('edge-tts-upgrade-switch'),
                    onPressed: () {
                      unawaited(_stopPreview());
                      ref
                          .read(learningSettingsProvider.notifier)
                          .switchToEdgeTtsFromPrompt();
                      Navigator.of(context).pop();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(192, 46),
                      backgroundColor: AppDesignTokens.brandGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      '立即切换为 Edge 神经语音',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                '之后可随时在「设置 → 朗读语音」中切换引擎与音色',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF77857D),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EngineComparisonCard extends StatelessWidget {
  const _EngineComparisonCard({
    required this.title,
    required this.badge,
    required this.highlighted,
    required this.points,
  });

  final String title;
  final String badge;
  final bool highlighted;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? const Color(0xFFF3FBF2) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlighted
              ? AppDesignTokens.brandGreen
              : const Color(0xFFE0E6E2),
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2A24),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: highlighted
                      ? AppDesignTokens.brandGreen
                      : const Color(0xFFEDF1EE),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: highlighted ? Colors.white : const Color(0xFF5D6B63),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final String point in points) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      highlighted
                          ? Icons.check_circle_rounded
                          : Icons.check_rounded,
                      size: 16,
                      color: highlighted
                          ? AppDesignTokens.brandGreen
                          : const Color(0xFF7B8B82),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        color: Color(0xFF3E4C44),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
