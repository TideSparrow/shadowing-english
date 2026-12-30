<p align="center">
  <img src="assets/img/app_icon.png" alt="Shadowing English app icon" width="112" />
</p>

<h1 align="center">Shadowing English</h1>

> A local-first English shadowing app for listening and speaking practice with your own videos and subtitles.

> 使用自己的视频和字幕，通过逐句精听、重复播放和影子跟读练习英语听力与口语。

[English](README_EN.md) · 中文

[![License: MIT](https://img.shields.io/badge/License-MIT-0F766E.svg)](LICENSE)
[![CI](https://github.com/TideSparrow/shadowing-english/actions/workflows/lint.yaml/badge.svg)](https://github.com/TideSparrow/shadowing-english/actions/workflows/lint.yaml)
[![Flutter 3.44.4](https://img.shields.io/badge/Flutter-3.44.4-02569B?logo=flutter&logoColor=white)](.fvmrc)
[![Latest release](https://img.shields.io/github/v/release/TideSparrow/shadowing-english?display_name=tag&sort=semver)](https://github.com/TideSparrow/shadowing-english/releases/latest)
[![Release platforms](https://img.shields.io/badge/Release-Android%20%7C%20macOS%20%7C%20Linux%20%7C%20Windows-475569)](https://github.com/TideSparrow/shadowing-english/releases/latest)
[![GitHub stars](https://img.shields.io/github/stars/TideSparrow/shadowing-english?style=flat)](https://github.com/TideSparrow/shadowing-english/stargazers)
[![GitHub issues](https://img.shields.io/github/issues/TideSparrow/shadowing-english)](https://github.com/TideSparrow/shadowing-english/issues)
[![请我喝杯咖啡](https://img.shields.io/badge/请我喝杯咖啡-FFDD00?logo=buymeacoffee&logoColor=000000)](https://buymeacoffee.com/marklongpcm)

[下载最新版](https://github.com/TideSparrow/shadowing-english/releases/latest) · [在线神经语音朗读](#在线神经语音朗读edge-tts) · [字幕功能说明](#字幕功能从导入到逐词跟读) · [精讲使用与 Token 说明](#精讲与复习) · [从源码运行](#从源码运行) · [导入学习素材](#导入学习素材)

**未来功能规划**：先完善学习、复习与视频播放联动，再推进语境单词本、图像词卡与背词、雅思参考词表覆盖任务，以及随机接话和录音配音。[查看规划与实施顺序](ROADMAP.md)（规划中，非已上线功能）。

后续规划参考：[人人都能用英语 / Enjoy](https://github.com/ZuodaoTech/everyone-can-use-english)，重点研究学习方法与 AI 辅助训练流程，具体改进项见路线图。

## 视频简介

[![点击播放 Shadowing English 宣传视频](assets/showcase/promo-cover.jpg)](https://tidesparrow.github.io/shadowing-english/media/shadowing-english-promo.mp4)

[▶ 直接播放宣传视频（MP4 · 1080p 60fps 含中文配音）](https://tidesparrow.github.io/shadowing-english/media/shadowing-english-promo.mp4)

## 功能截图

| 播放与逐句精听 | 导入本地视频与字幕 |
| :---: | :---: |
| <img src="assets/showcase/player.png" alt="逐句精听、播放控制和字幕面板" width="100%" /> | <img src="assets/showcase/import-course.jpg" alt="导入本地视频与字幕的流程" width="100%" /> |
| 点按字幕、循环难句，在视频与原句之间保持专注。 | 选择自己的媒体与字幕，确认匹配后开始学习。 |
| AI 字幕精讲 · 理解句子的真实含义 | 精讲库 · 保存后反复复习 |
| <img src="assets/showcase/lesson-dialog.jpg" alt="真实 App 精讲弹窗：场景理解、表达拆解、用法对照，以及接口返回的 Token 用量、播放讲解和独立语速" width="100%" /> | <img src="assets/showcase/lesson-library.jpg" alt="真实 App 精讲库：已保存的卡片、课程筛选、搜索与卡片列表切换" width="100%" /> |
| 根据当前句和附近对白整理解释、误区与例句；首次解析会消耗自己的模型 Token。 | 卡片自动保存到本机，复看不再请求 AI；支持卡片／列表切换，超过 24 组显示分页。 |
| 在线神经语音朗读（Edge TTS） | 精讲对话例句 · 独立播放与倍速 |
| <img src="assets/showcase/edge-tts-settings.jpg" alt="Edge 神经语音设置：免 API Key 切换中英文神经音色、试听、自动回退与本地缓存管理" width="100%" /> | <img src="assets/showcase/lesson-dialogue-playback.jpg" alt="精讲迁移对话例句支持单句播放、加载态防连点与独立倍速调节" width="100%" /> |
| 免费内置美／英／澳多口音神经语音，带本地缓存与断网自动回退。 | 每条迁移对话例句均可独立点播和调节倍速，不打扰原有讲解流程。 |
| 点词查译与上下文 | 全文逐词阅读与播放联动 |
| <img src="assets/showcase/word-lookup-popup.png" alt="点按逐句字幕单词后显示的翻译和上下文弹窗" width="100%" /> | <img src="assets/showcase/full-transcript-reader.png" alt="逐词全文阅读器，当前播放句和单词会自动高亮" width="100%" /> |
| 点按字幕单词，立即查看释义、原句上下文，并可收藏或播放发音。 | 打开全文逐词阅读器，播放进度会同步定位当前句和单词。 |
| 视频字幕点词弹窗 | |
| <img src="assets/showcase/video-subtitle-lookup.png" alt="直接点按视频字幕中的单词后显示的翻译弹窗" width="100%" /> | |
| 视频正在播放时，也能直接点按画面字幕里的单词查看释义。 | |
| 三遍学习法 | 学习成长与等级 |
| <img src="assets/showcase/learning-guide.jpg" alt="Shadowing English 的三遍学习法页面" width="100%" /> | <img src="assets/showcase/growth.png" alt="学习成长、等级和学习路线" width="100%" /> |
| 先理解，再精听，最后跟读。 | 记录练习、积累经验，清楚看到下一步。 |
| 单词本 | 短语复习 |
| <img src="assets/showcase/words.jpg" alt="单词本与词义查看" width="100%" /> | <img src="assets/showcase/phrases.jpg" alt="短语收藏与复习空间" width="100%" /> |
| 将查过的重点单词留在语境中继续复习。 | 收藏值得反复开口练习的表达。 |
| 字幕、翻译与播放设置 | |
| <img src="assets/showcase/settings.jpg" alt="字幕、翻译和播放相关设置" width="100%" /> | |
| 按自己的学习方式配置字幕与辅助能力。 | |

Shadowing English 是一个 English shadowing app：你导入自己有权使用的本地视频和字幕，用真实场景完成听懂、重复、模仿和开口表达。项目不提供任何影视、课程或字幕资源；学习素材保留在你的设备上。

## 什么是 Shadowing English

影子跟读不是只跟着念一遍台词。它把英语听力练习和英语口语练习放在同一段真实视频里：先理解内容，再辨认声音，最后模仿说话者的节奏、连读、语调和发音。

你可以把自己想看的内容变成字幕英语学习材料。单词和短语不会脱离语境，下一次也能回到原来的句子继续练。

## 影子跟读怎么学

1. **理解 Understand**：打开双语字幕，先了解剧情、人物关系和说话语气。
2. **精听 Listen**：切换到英文字幕，逐句定位、重复播放，把难句听清楚。
3. **跟读 Shadow**：减少字幕辅助，模仿原声的节奏、连读、重音与语调。

短句循环让听觉识别和口语输出不断衔接。每次只练几句，也能逐步从“看懂字幕”走到“听懂并说出来”。

## 核心功能

- **本地视频导入**：从设备选择自己的视频文件夹，建立个人课程库。
- **课程资源目录**：在课程卡片或详情中查看视频、字幕目录；桌面端移动文件夹后可预览并重新关联，保留学习进度和生词，缺失剧集不删除，新视频按需导入。
- **字幕导入与匹配**：导入 `.srt` 或 `.vtt` 字幕，按文件名和集数标记匹配视频与字幕。
- **逐句字幕导航**：点按字幕定位播放位置，在完整视频中专注当前句子。
- **单句与 AB 区间循环**：通过“循环”菜单选择 AB 区间，或连续选择几句字幕，反复精听同一段对白；字幕选区与端点双向同步。[查看截图与用法](#ab-区间循环)。
- **字幕显示模式**：根据学习阶段切换英文、双语或隐藏字幕。
- **字幕查词**：点按字幕中的单词查看释义，并保留在原始语境里。
- **逐词全文阅读**：打开全文后，当前播放句和单词会自动高亮定位。
- **视频字幕点词**：播放画面中的字幕单词同样可以直接点按查词。
- **在线神经语音朗读（Edge TTS）**：无需 API Key，内置微软 Edge 在线神经语音（美式／英式／澳式共 8 种英文音色与 4 种中文音色），统一用于点词发音、短语朗读、精讲讲解与对话例句；带本地音频缓存、后台预加载、加载态防连点，弱网或离线时自动回退至设备本地语音。[查看语音特色](#在线神经语音朗读edge-tts)。
- **AI 字幕精讲（消耗 Token）**：点击“精讲这句”，结合附近对白理解当前句，生成场景理解、表达拆解和用法对照三张卡片，自动保存供复习；除整卡语音讲解外，每条对话例句均支持独立播放与倍速调整。[使用方法与 Token 说明](#精讲与复习)。
- **单词与短语收藏**：将值得复习的单词和表达保存到单词本、短语库。点击单词卡片即可查看发音、完整释义与原视频语境；点击短语卡片可直接跳回原视频时间点；旧生词支持重新关联影片，影片语境随字幕大小写设置显示并保留原始台词。
- **Anki 导出**：收藏单词和短语可导出为自带卡片样式的 `.apkg` 牌组，也支持 TSV／CSV，保留音标、释义、多条原句、翻译及剧集时间点。
- **Shadowing 跟读模式**：记录每次跟读练习，让开口练习进入学习进度。
- **学习成长**：查看学习时长、句子、短语、课程进度、等级与成就。
- **可选 AI 字幕**：为没有现成字幕的视频生成或切换字幕，需要自行配置服务商。
- **本地优先**：视频、字幕和学习记录以设备本地内容为中心。

## 在线神经语音朗读（Edge TTS）

系统自带的离线语音往往偏机械，练听力和跟读时不够自然。Shadowing English 内置了微软 Edge 在线神经语音，**免费且无需配置 API Key**，打开即可使用更接近真人的朗读效果：

| 在线神经语音 vs 系统本地语音 | 多口音音色、试听与本地缓存管理 |
| :---: | :---: |
| <img src="assets/showcase/edge-tts-upgrade.jpg" alt="Edge 神经语音升级引导：对比在线神经语音与系统本地语音，支持一键试听和切换" width="100%" /> | <img src="assets/showcase/edge-tts-settings.jpg" alt="设置中的朗读语音面板：支持选择美式/英式/澳式英文音色、中文讲解音色、断网回退和清理缓存" width="100%" /> |

- **多口音中英文音色**：内置 8 种英文神经音色（美式 Jenny / Aria / Guy / Andrew / Emma、英式 Sonia / Ryan、澳式 Natasha）与 4 种中文神经音色（Xiaoxiao / Xiaoyi / Yunxi / Yunyang），可在「设置 → 朗读」随时试听并切换。
- **覆盖全学习链路**：统一驱动字幕点词发音、单词本与短语库朗读、AI 字幕精讲的整卡讲解与单句对话例句、以及跟读指导的中文语音播报。
- **缓存与预加载**：合成后的音频自动缓存在本地（可在设置中查看缓存占用并一键清理），精讲讲解与对话例句支持后台静默预加载，减少等待；点击播放时提供加载态反馈并防止重复点击。
- **离线自动回退**：开启「在线失败时自动回退本地语音」后，断网或弱网环境会自动切换回设备系统语音，不打断学习。

## AB 区间循环

把连续几句对白圈成一段反复听，练习连读、语调和整段跟读。播放器“循环”菜单明确区分单句循环与 AB 区间循环。

<img src="assets/showcase/ab-loop.jpg" alt="AB 区间循环实际界面：上方显示本轮播放进度，下方全片时间轴显示 A/B 圆球，右侧连续字幕高亮，顶部可直接退出循环" width="100%" />

- **从播放器开始**：点击“循环”→“AB 区间循环”，上方“本轮”进度条显示当前循环已播时长，可拖动定位；下方保留全片时间轴，拖动 A/B 圆球调整循环范围，支持短句选区。A 点默认是当前句开头，B 点默认在 A 后约 2 分钟（不足时取视频结尾），拖动任一圆球即可扩大或缩小范围。
- **按字幕选区**：点击右侧蓝色标题区的“选择循环区间”，依次选择首句和尾句，中间字幕自动全选，不能跳句。点击“完成选择”后播放，进度条同步显示 A/B 范围；同一个按钮随后变为“退出循环”。
- **微调与退出**：拖动端点时暂停播放，画面和当前字幕跟随 A/B 边界预览，连续字幕高亮同步更新；点击“×”或“退出循环”后回到 A 点，并恢复普通进度条。

横屏、竖屏和全屏均支持，旋转屏幕会保留选区。播放到 B 会自动回到 A；上方控制本轮播放位置，下方控制全片中的 A/B 范围；退出循环后恢复普通进度条。只想重复一句时，可使用字幕行旁的单句循环按钮。

## 导出到 Anki

在“单词本”或“短语库”顶部点击“导出”，选择收藏单词、收藏短语和格式。Anki、CSV、TSV 中的英文语境与短语均按点击导出时的“英文字幕大小写”设置生成，收藏原文保持不变。默认 `.apkg` 自带卡片模板，保存后在 Anki 中导入即可；手机通过系统分享菜单选择保存或导入 Anki。

相同表达会合并多条语境。`.apkg` 使用稳定标识，重复导入可更新原卡片；在 Anki 中选择更新现有笔记即可，已有复习进度会保留。取消收藏不会自动删除此前导入 Anki 的卡片。导出只读取本地内容，不包含音视频片段，也不会改变应用内的复习计划。

`.apkg` 卡片正反面支持实时英文朗读，不打包音频文件。官方 Anki 使用原生朗读；允许卡片脚本且提供 Web Speech API 的网页客户端显示“朗读”按钮，使用设备上的本地英语语音，不调用外部语音 API。客户端禁用脚本或设备缺少英语语音时会无法朗读，不应出现原始朗读指令。官方原生朗读需要 Anki 2.1.20+、AnkiMobile 2.0.56+ 或 AnkiDroid 2.17+；Linux 需配置可用的 TTS 插件。旧牌组需重新导出、导入，并允许更新卡片模板。

CSV／TSV 均为普通纯文本表格，首行为相同的中文表头：英文、音标、释义、原句语境、原句翻译、来源、时间点、类型，不包含 Anki 配置行。两种格式保留原句换行，采用带 BOM 的 UTF-8 编码，方便表格软件识别中文；CSV 使用逗号分隔，TSV 使用制表符分隔。

## 字幕功能：从导入到逐词跟读

Shadowing English 不只是在视频上显示一句字幕，而是把字幕变成可以定位、循环、查词和跟读的学习时间轴。你可以按素材情况选择以下方式：

- **导入外部字幕**：支持 `.srt` 和 `.vtt`。已有质量较好的字幕时，这是最直接的方式；英文和中文字幕可以按文件名自动匹配。
- **切换视频内置字幕**：如果视频文件本身带有可切换字幕轨道，可以在播放器的字幕菜单中选择，不需要先把字幕从视频中导出。
- **AI生成可跟读的词级同步字幕**：没有现成字幕，或现有字幕只有整句时间轴时，可以让 AI 识别音频，为每个英文单词生成开始和结束时间。

### 如何使用 AI 字幕

1. 打开“设置”，在“AI生成可跟读的词级同步字幕”中选择 ASR 服务商并填写自己的 API Key。目前支持阿里云百炼（默认）和腾讯云；OpenAI 字幕生成入口已暂时移除，OpenAI 翻译仍可正常使用。
2. 如果需要中英双语，保持“生成双语字幕”开启，并配置翻译服务；只需要英文字幕时可以关闭它。
3. 导入并播放视频，在播放器中点击“AI生成可跟读的词级同步字幕”。生成过程中可以看到识别、翻译和保存进度。
4. 生成成功后，字幕会保存在本机并用于播放。进入“设置 → 管理 AI 字幕”，可以查看、按单词修改文本、导出、重新生成或删除字幕。

AI 中文翻译会按句子编号批量处理，每批最多 40 句，并根据文本长度进一步分批；已完成的翻译会保留，重试时只补未完成的部分。

生成字幕会调用你选择的第三方服务，可能产生少量费用。API Key 请只填写在应用设置中，不要提交到仓库、截图或公开日志里。

### 它是怎么工作的

```text
本地视频
  → 在设备上提取并分段音频
  → ASR 服务识别英文和词级时间戳
  → 本地合并、检查并修复时间轴
  → 可选批量生成中文翻译
  → 保存到本机并随播放逐词高亮
```

如果素材已有英文外部字幕或可读取的内置字幕，应用会把它作为参考：保留更完整、可靠的原字幕文本，再利用语音识别结果补充或校准单词时间。参考字幕不会被静默覆盖；当识别结果或时间轴需要修复时，应用会给出提示。没有参考字幕时，则直接根据视频音频生成英文文本和时间轴。

### 相比普通字幕的优势

- **逐词同步，而不只是整句同步**：正在说的单词会随播放高亮，更容易辨认连读、弱读和重音。
- **字幕直接参与学习**：点一句即可跳转，难句可以循环；点单词可查译，也可以在全文阅读中跟随播放定位。
- **充分利用已有字幕**：质量较好的原字幕负责正文，AI 更专注于补全词级时间，减少纯语音识别造成的漏词和错词。
- **生成结果可管理**：字幕保存在本机，可以编辑、导出、重新生成和删除，不必每次播放都重新调用服务。
- **失败时尽量保留可用结果**：应用会在本地修复常见的时间重叠、缺失时间戳等问题，并在中文翻译未完成时优先保留已经生成的英文字幕。

AI 识别仍可能受到背景音乐、多人重叠说话、口音和录音质量影响。重要内容建议使用已有字幕作为参考，并在“管理 AI 字幕”中检查后再长期使用。

## 精讲与复习

遇到“每个词都认识，却不明白整句意思”的对白，可以用精讲结合附近字幕解释说话人的意思、关键表达与常见误区，并用带场景的例句练习迁移。

**首次解析会消耗你自己配置的大模型 Token，可能产生服务商费用；已保存的卡片可在本机直接复习。**

[查看精讲弹窗实拍](assets/showcase/lesson-dialog.jpg) · [查看精讲库实拍](assets/showcase/lesson-library.jpg)

<img src="assets/showcase/lesson-dialogue-playback.jpg" alt="精讲卡片中的迁移对话例句：每条支持独立播放与停止，顶部支持独立对话倍速调节" width="100%" />

### 如何使用

1. **配置 AI**：打开“设置 → 翻译”，选择大模型服务，填写自己的 API Key、接口地址和模型。普通机器翻译接口不支持精讲；未配置大模型时不会发起解析。
2. **解析当前句**：播放带英文字幕的视频，在想理解的句子处点击播放器右上角的“精讲这句”，或在字幕句子的菜单中选择同名操作。播放器会暂停；如果这句尚未保存，点击后即向已配置的 AI 发起解析，结合附近对白补全当前句。
3. **查看三张卡片**：在弹窗中切换“场景理解”“表达拆解”“用法对照”，分别看懂整句自然译文、表达为什么这样理解，以及其他场景怎么说。顶部显示接口返回的输入、输出和总 Token。
4. **听讲解与跟读例句**：点击底部“播放讲解”朗读中英文讲解稿并自动切换卡片，旁边的“语速”默认跟随系统设置，也可独立选择 `0.5×`–`3×` 并记住（播放中调整从下一句生效）。同时，每条迁移对话例句旁都带有独立的**播放／停止**按钮和**对话倍速**选择，支持加载态防连点与后台预加载，方便单独反复精听例句，不影响原讲解内容与语速。可随时停止、查看讲解稿或回看原片。
5. **下次复习**：生成成功后自动保存。进入全局侧边栏“精讲”，或播放器字幕侧栏的“精讲”页签，直接打开已保存内容。精讲库默认卡片模式，可切换列表；每页 24 组，搜索和课程筛选覆盖全部精讲。小插画已内置，无需另外生成。

### Token 与费用

| 操作 | 是否消耗精讲 Token |
| --- | --- |
| 为尚未保存的句子生成一组精讲 | **会**。提示词和附近字幕作为输入，三张卡片和讲解稿作为输出，均使用自己的模型额度。 |
| 解析失败后点击“重试” | 会重新发起 AI 请求，可能再次消耗 Token、产生费用。 |
| 打开已保存卡片、搜索、筛选、翻页 | **不会**。只读取本机保存的内容。 |
| 播放已有讲解稿、调整语速、显示内置插画 | **不会**。使用设备语音与内置图片，不请求精讲模型。 |

额度与费用以自己配置的服务商和模型规则为准；上下文和生成内容的长度会影响消耗，没有固定的“每组卡片价格”。弹窗记录的是接口实际返回的用量；**“接口未返回用量”不代表零消耗**。截图中的 Token 仅是那次解析的历史记录，不是固定额度。

同一来源的字幕或周围语境变化、删除卡片后重新解析，都会产生新的 AI 请求。应用不会后台预生成或自动重试；关闭弹窗会取消客户端请求，但已经开始的服务端处理仍可能计费。AI 字幕生成是另外一项服务，费用按对应服务商规则计算。

支持导入字幕、AI 字幕和可提取为文本的内嵌英文字幕；内嵌字幕提取依赖本机 FFmpeg。图片字幕和画面中烧录的字幕，需要先导入英文字幕或生成 AI 字幕。精讲只发送选中的字幕和附近语境，不上传视频。解释仅依据字幕，理解时仍应结合原片核对；例句与装饰插画不代表原片事实。

## 为什么使用它

- **从你真正想看的视频开始**：看视频学英语不必依赖固定课程包。
- **让表达留在场景中**：单词、句子和短语来自真实对话，而不是孤立列表。
- **同一句可以反复练**：逐句定位与循环播放适合精听和 English shadowing practice。
- **听力和口语一起练**：先听懂，再跟读，减少“认识但说不出”的断层。
- **素材由你掌控**：本地视频和字幕不会被项目服务器收集或分发。

## 开始使用

### 下载应用

[最新正式版](https://github.com/TideSparrow/shadowing-english/releases/latest)提供以下安装包：

- Android：APK
- macOS：DMG
- Linux：x64 `.tar.gz`
- Windows：x64 `.zip`

前往 [Releases](https://github.com/TideSparrow/shadowing-english/releases/latest) 选择对应平台下载。

从 v0.1.2 起，每个版本附带 `SHA256SUMS.txt`，可用于校验下载文件是否完整。

桌面安装包内置了用于本地音频提取的精简版 FFmpeg，无需用户额外安装；许可证和构建信息会随应用一起发布。

本地跟读录音、回放和原声波形对照无需 API 密钥。Linux 桌面版运行需要 `libsecret-1-0`，从源码构建还需要 `libsecret-1-dev`。麦克风录音依赖 `pulseaudio-utils`（提供 `parecord` 和 `pactl`）及可用的 PulseAudio 服务，PipeWire 环境需启用 PulseAudio 兼容服务。

### 跟读指导

1. 在火山方舟[开通 Doubao Seed 2.1 Lite](https://ark.volcengine.com/region:cn-beijing/openManagement)，并[创建 API Key](https://ark.volcengine.com/region:cn-beijing/apiKey)。
2. 把 Key 填在「设置 · 跟读指导」，输入会自动保存。
3. 在「跟读对照」录完后点「获取指导」。首次提交会提示计费，提交会将本句字幕、视频原声和你的录音发给火山方舟。

豆包返回中文建议，设备会自动朗读。你可以回听视频原声和自己的录音，再重录一次。同一句的诊断建议和录音保存在本机，可在「练习记录」中回顾。已有的历史评分也可以从这里打开。回顾无需重新提交。

每次提交按音频和文字用量后付费。界面会按本次音频长度和一段简短回复估算费用，实际扣费以方舟账单为准。[方舟模型计费](https://docs.volcengine.com/docs/ark/model-pricing?lang=zh)

| 发音指导 | 同句练习记录 |
| :---: | :---: |
| <img src="assets/showcase/pronunciation-guidance.jpg" alt="发音指导弹窗，支持回听视频原声、自己的录音和中文指导" width="100%" /> | <img src="assets/showcase/pronunciation-practice-history.jpg" alt="同一句的多次跟读练习记录" width="100%" /> |

### 从源码运行

需要 Flutter 3.44.4；FVM 和 VS Code 都是可选工具。推荐通过 FVM 固定版本，使用前先安装 [FVM](https://fvm.app/documentation/getting-started/installation)。

```bash
git clone https://github.com/TideSparrow/shadowing-english.git
cd shadowing-english
fvm use 3.44.4
fvm flutter pub get
fvm flutter run
```

在 VS Code 中安装 Flutter 与 Dart 扩展，打开项目根目录后，选择运行和调试配置 `Flutter - Prod (select device)`，再按 F5。项目会通过 `.fvm/flutter_sdk` 使用固定的 Flutter 版本；请不要提交本机 SDK 路径、设备 ID 或密钥。

如果使用自己的 Flutter 环境，也可以执行：

```bash
flutter pub get
flutter run
```

不使用 VS Code 时，在终端执行 `flutter devices`，再执行 `flutter run -d <device-id>`。环境检查、目录结构和修改入口见 [参与开发指南](CONTRIBUTING.md)。

## 导入学习素材

推荐让视频与字幕使用相同的集数命名，例如：

```text
Friends-S01E01.mp4
Friends-S01E01.en.srt
Friends-S01E01.zh.srt
```

英文字幕可以是同名的 `Friends-S01E01.srt`，也可以通过 `.en`、`_en`、`english` 等文件名标记识别。导入前请确认你拥有相应媒体和字幕的使用权。

更多说明见 [RESOURCE_SETUP.md](RESOURCE_SETUP.md)。仓库不附带影视内容、商业字幕或未经授权的学习资源。

## 隐私

- 视频、字幕和学习记录以本地设备为中心保存和管理。
- 项目不会提供或托管你的课程资源。
- 如果你启用 AI 字幕、翻译或精讲，会使用你自行配置的第三方服务；相应请求由该服务商处理。

## 参与贡献

欢迎提交 [Issue](https://github.com/TideSparrow/shadowing-english/issues)，尤其是字幕匹配、播放器与跨平台问题。准备 Pull Request 前，建议先开 Issue 讨论；请不要提交未经授权的视频、字幕或课程资源。

## 支持项目

如果 Shadowing English 对你的英语学习有帮助，欢迎 [请我喝杯咖啡](https://buymeacoffee.com/marklongpcm)，支持项目维护、问题修复和功能改进。

赞助完全自愿，不影响应用的使用或 MIT 开源许可。也欢迎通过 Star、Issue 和 Pull Request 支持项目。

## License

Shadowing English 使用 [MIT License](LICENSE) 开源。

如果你正在寻找一个用本地视频练习英语听力、英语跟读和英语口语表达的工具，欢迎试试 Shadowing English。

## ⭐ TideSparrow 的其他项目

- [VoxFoundry](https://github.com/TideSparrow/VoxFoundry) — 开源、本地优先的 AI 语音工作站（纯 Rust ~5.3 MB）：支持离线声音克隆、310+ 神经语音多角色编排、逐句同步字幕/音频导出与全局划词朗读，零 API Key 开箱即用。
- [Browser Game Hub](https://browsergamehub.net/?utm_source=shadowing_english&utm_medium=referral&utm_campaign=github_readme&utm_content=zh) — 免费浏览器游戏合集，打开网页就能玩。
- [BlockGames](https://freeblockgames.com/?utm_source=shadowing_english&utm_medium=referral&utm_campaign=github_readme&utm_content=zh) — 免费在线方块游戏合集，涵盖消除、流沙、打砖块与 3D 体素玩法，打开网页就能玩。
- [Delivery Kalesh](https://deliverykalesh.online/?utm_source=shadowing_english&utm_medium=referral&utm_campaign=github_readme&utm_content=zh) — 免费在线街头摩托竞速游戏，支持电脑与手机浏览器直接游玩，抢夺包裹、躲避车流，与好友竞速送达。
- [World Night Ride](https://worldnightride.online/?utm_source=shadowing_english&utm_medium=referral&utm_campaign=github_readme&utm_content=zh) — 免费在线夜间城市漫游驾驶游戏，基于真实 OpenStreetMap 地图畅游台北、香港、曼谷、上海、吉隆坡、首尔与伦敦 7 座城市，打开网页就能玩。
