import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/data/word_pronunciation_service.dart';
import '../../../shared/presentation/pad/app_design_tokens.dart';
import 'settings_rows.dart';

class TtsEngineModeSelector extends StatelessWidget {
  const TtsEngineModeSelector({
    required this.isEdgeSelected,
    required this.onSelectEdge,
    required this.onSelectLocal,
    super.key,
  });

  final bool isEdgeSelected;
  final VoidCallback onSelectEdge;
  final VoidCallback onSelectLocal;

  @override
  Widget build(BuildContext context) {
    final bool compact = MediaQuery.sizeOf(context).width < 680;
    final Widget edgeCard = _EngineOptionCard(
      key: const Key('tts-engine-card-edge'),
      title: 'Edge 神经语音（在线）',
      badge: '推荐',
      description: '接近真人的神经语音，连读重音自然；需联网，支持本地缓存与断网自动回退。',
      selected: isEdgeSelected,
      onTap: onSelectEdge,
    );
    final Widget localCard = _EngineOptionCard(
      key: const Key('tts-engine-card-local'),
      title: '系统本地语音（离线）',
      description: '完全离线零延迟，不依赖网络；音质取决于当前设备自带的系统语音包。',
      selected: !isEdgeSelected,
      onTap: onSelectLocal,
    );

    return SettingsRowFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SettingsTitleBlock(
            title: '朗读语音引擎',
            description: kIsWeb
                ? '网页端使用浏览器本地语音朗读。'
                : '新安装默认使用 Edge 神经语音；可随时切换，两种模式对比如下：',
          ),
          if (!kIsWeb) ...<Widget>[
            const SizedBox(height: 12),
            if (compact)
              Column(
                children: <Widget>[
                  edgeCard,
                  const SizedBox(height: 10),
                  localCard,
                ],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: edgeCard),
                    const SizedBox(width: 12),
                    Expanded(child: localCard),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _EngineOptionCard extends StatelessWidget {
  const _EngineOptionCard({
    required this.title,
    required this.description,
    required this.selected,
    required this.onTap,
    this.badge,
    super.key,
  });

  final String title;
  final String? badge;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF2FBF0) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppDesignTokens.brandGreen
                  : const Color(0xFFD8E0DA),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2A24),
                          ),
                        ),
                        if (badge != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppDesignTokens.brandGreen,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              badge!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 20,
                    color: selected
                        ? AppDesignTokens.brandGreen
                        : const Color(0xFFB5C0B8),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: Color(0xFF5A6860),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EdgeTtsChineseVoiceRow extends ConsumerStatefulWidget {
  const EdgeTtsChineseVoiceRow({
    required this.selectedVoice,
    required this.selectedRate,
    required this.onChanged,
    super.key,
  });

  final String selectedVoice;
  final double selectedRate;
  final ValueChanged<String?> onChanged;

  @override
  ConsumerState<EdgeTtsChineseVoiceRow> createState() =>
      _EdgeTtsChineseVoiceRowState();
}

class _EdgeTtsChineseVoiceRowState
    extends ConsumerState<EdgeTtsChineseVoiceRow> {
  bool _previewing = false;
  int _previewVersion = 0;
  WordPronunciationService? _speech;

  @override
  void didUpdateWidget(covariant EdgeTtsChineseVoiceRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedVoice != widget.selectedVoice ||
        oldWidget.selectedRate != widget.selectedRate) {
      unawaited(_stopPreview());
    }
  }

  Future<void> _stopPreview() async {
    _previewVersion++;
    final WordPronunciationService? speech = _speech;
    _speech = null;
    if (mounted && _previewing) setState(() => _previewing = false);
    try {
      await speech?.stop();
    } catch (_) {}
  }

  Future<void> _preview() async {
    if (_previewing) return;
    final int version = ++_previewVersion;
    setState(() => _previewing = true);
    try {
      _speech = ref.read(wordPronunciationServiceProvider);
      await _speech!.speak(
        '你好，这里用自然语调为你朗读中文讲解。',
        language: 'zh-CN',
      );
    } catch (_) {
      if (mounted && version == _previewVersion) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('中文试听失败，请检查网络连接。')),
        );
      }
    } finally {
      if (mounted) {
        ref.invalidate(edgeTtsCacheStatsProvider);
      }
      if (mounted && version == _previewVersion) {
        _speech = null;
        setState(() => _previewing = false);
      }
    }
  }

  @override
  void dispose() {
    _previewing = false;
    unawaited(_stopPreview());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String value = resolveEdgeChineseVoice(widget.selectedVoice);
    const Widget title = SettingsTitleBlock(
      title: '中文讲解音色',
      description: '用于精讲课程中文段落与 AI 发音指导播报。',
    );
    final Widget dropdown = DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB9CDBE)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            borderRadius: BorderRadius.circular(16),
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFF53625A),
            ),
            items: <DropdownMenuItem<String>>[
              for (final EdgeTtsVoiceOption voice in edgeChineseVoices)
                DropdownMenuItem<String>(
                  value: voice.id,
                  child: Text(
                    voice.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: widget.onChanged,
          ),
        ),
      ),
    );
    final Widget preview = OutlinedButton.icon(
      key: const Key('tts-chinese-voice-preview'),
      onPressed: _previewing ? _stopPreview : _preview,
      icon: Icon(
        _previewing ? Icons.stop_rounded : Icons.volume_up_outlined,
        size: 18,
      ),
      label: Text(_previewing ? '停止' : '试听'),
      style: OutlinedButton.styleFrom(minimumSize: const Size(88, 48)),
    );

    return SettingsRowFrame(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                title,
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(child: dropdown),
                    const SizedBox(width: 10),
                    preview,
                  ],
                ),
              ],
            );
          }
          return Row(
            children: <Widget>[
              const Expanded(child: title),
              const SizedBox(width: 16),
              SizedBox(width: 240, child: dropdown),
              const SizedBox(width: 10),
              preview,
            ],
          );
        },
      ),
    );
  }
}

class EdgeTtsCacheRow extends ConsumerStatefulWidget {
  const EdgeTtsCacheRow({super.key});

  @override
  ConsumerState<EdgeTtsCacheRow> createState() => _EdgeTtsCacheRowState();
}

class _EdgeTtsCacheRowState extends ConsumerState<EdgeTtsCacheRow> {
  bool _clearing = false;

  Future<void> _clearCache() async {
    if (_clearing) return;
    setState(() => _clearing = true);
    try {
      await ref.read(edgeTtsClientProvider).clearCache();
      ref.invalidate(edgeTtsCacheStatsProvider);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('已清理本地语音缓存。')));
      }
    } finally {
      if (mounted) setState(() => _clearing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EdgeTtsCacheStats> statsAsync = ref.watch(
      edgeTtsCacheStatsProvider,
    );
    final EdgeTtsCacheStats stats = statsAsync.value ?? EdgeTtsCacheStats.empty;
    final String description = statsAsync.isLoading
        ? '正在统计本地语音缓存...'
        : '已缓存 ${stats.formattedSize}（约 ${stats.fileCount} 条单词与句子，重复点读零延迟）';

    return SettingsRowFrame(
      child: Row(
        children: <Widget>[
          Expanded(
            child: SettingsTitleBlock(
              title: '本地语音缓存',
              description: description,
            ),
          ),
          const SizedBox(width: 16),
          OutlinedButton(
            key: const Key('tts-clear-cache'),
            onPressed: _clearing || stats.fileCount == 0 ? null : _clearCache,
            style: OutlinedButton.styleFrom(minimumSize: const Size(96, 44)),
            child: Text(_clearing ? '清理中...' : '清理缓存'),
          ),
        ],
      ),
    );
  }
}
