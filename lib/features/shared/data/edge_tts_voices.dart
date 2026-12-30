class EdgeTtsVoiceOption {
  const EdgeTtsVoiceOption({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.locale,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String locale;
}

const String edgeTtsEngineId = 'edge_tts';
const String defaultEdgeEnglishVoice = 'en-US-JennyNeural';
const String defaultEdgeChineseVoice = 'zh-CN-XiaoxiaoNeural';

const List<EdgeTtsVoiceOption> edgeEnglishVoices = <EdgeTtsVoiceOption>[
  EdgeTtsVoiceOption(
    id: 'en-US-JennyNeural',
    label: '美式英语 · Jenny（女声 · 自然）',
    shortLabel: 'Jenny',
    locale: 'en-US',
  ),
  EdgeTtsVoiceOption(
    id: 'en-US-AriaNeural',
    label: '美式英语 · Aria（女声 · 清晰）',
    shortLabel: 'Aria',
    locale: 'en-US',
  ),
  EdgeTtsVoiceOption(
    id: 'en-US-GuyNeural',
    label: '美式英语 · Guy（男声 · 沉稳）',
    shortLabel: 'Guy',
    locale: 'en-US',
  ),
  EdgeTtsVoiceOption(
    id: 'en-US-AndrewMultilingualNeural',
    label: '美式英语 · Andrew（男声 · 温暖）',
    shortLabel: 'Andrew',
    locale: 'en-US',
  ),
  EdgeTtsVoiceOption(
    id: 'en-US-EmmaMultilingualNeural',
    label: '美式英语 · Emma（女声 · 多语自然）',
    shortLabel: 'Emma',
    locale: 'en-US',
  ),
  EdgeTtsVoiceOption(
    id: 'en-GB-SoniaNeural',
    label: '英式英语 · Sonia（女声 · 优雅）',
    shortLabel: 'Sonia',
    locale: 'en-GB',
  ),
  EdgeTtsVoiceOption(
    id: 'en-GB-RyanNeural',
    label: '英式英语 · Ryan（男声 · 清晰）',
    shortLabel: 'Ryan',
    locale: 'en-GB',
  ),
  EdgeTtsVoiceOption(
    id: 'en-AU-NatashaNeural',
    label: '澳式英语 · Natasha（女声 · 轻快）',
    shortLabel: 'Natasha',
    locale: 'en-AU',
  ),
];

const List<EdgeTtsVoiceOption> edgeChineseVoices = <EdgeTtsVoiceOption>[
  EdgeTtsVoiceOption(
    id: 'zh-CN-XiaoxiaoNeural',
    label: '普通话 · Xiaoxiao（女声 · 温和）',
    shortLabel: 'Xiaoxiao',
    locale: 'zh-CN',
  ),
  EdgeTtsVoiceOption(
    id: 'zh-CN-XiaoyiNeural',
    label: '普通话 · Xiaoyi（女声 · 轻快）',
    shortLabel: 'Xiaoyi',
    locale: 'zh-CN',
  ),
  EdgeTtsVoiceOption(
    id: 'zh-CN-YunxiNeural',
    label: '普通话 · Yunxi（男声 · 阳光）',
    shortLabel: 'Yunxi',
    locale: 'zh-CN',
  ),
  EdgeTtsVoiceOption(
    id: 'zh-CN-YunyangNeural',
    label: '普通话 · Yunyang（男声 · 专业）',
    shortLabel: 'Yunyang',
    locale: 'zh-CN',
  ),
];

String resolveEdgeEnglishVoice(String selectedVoice) {
  final String normalized = selectedVoice.trim();
  if (edgeEnglishVoices.any((EdgeTtsVoiceOption v) => v.id == normalized)) {
    return normalized;
  }
  return defaultEdgeEnglishVoice;
}

String resolveEdgeChineseVoice(String selectedVoice) {
  final String normalized = selectedVoice.trim();
  if (edgeChineseVoices.any((EdgeTtsVoiceOption v) => v.id == normalized)) {
    return normalized;
  }
  return defaultEdgeChineseVoice;
}
