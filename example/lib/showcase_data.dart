import 'package:flutter/painting.dart';
import 'package:shiori_ui/shiori_ui.dart';

/// Curated artistic seed color swatch for the theme studio.
class ShowcaseSeedSwatch {
  const ShowcaseSeedSwatch({
    required this.name,
    required this.hex,
    required this.color,
    required this.note,
  });

  final String name;
  final String hex;
  final Color color;
  final String note;
}

/// Topic summary item rendered in the console dashboard.
class ShowcaseTopic {
  const ShowcaseTopic({
    required this.id,
    required this.tag,
    required this.title,
    required this.summary,
    required this.heat,
    required this.participants,
    required this.peakWindow,
    required this.tone,
  });

  final String id;
  final String tag;
  final String title;
  final String summary;
  final String heat;
  final int participants;
  final String peakWindow;
  final ShioriBadgeTone tone;
}

/// Literary chapter card for the Digital Garden view.
class ShowcaseChapter {
  const ShowcaseChapter({
    required this.numeral,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.readingTime,
    required this.excerpt,
    required this.tag,
  });

  final String numeral;
  final String title;
  final String subtitle;
  final String date;
  final String readingTime;
  final String excerpt;
  final String tag;
}

/// Editorial persona entry for `ShioriPersonaCard`.
class ShowcasePersona {
  const ShowcasePersona({
    required this.name,
    required this.title,
    required this.summary,
    required this.traits,
    required this.activityBars,
    required this.messageCount,
    required this.rank,
  });

  final String name;
  final String title;
  final String summary;
  final List<String> traits;
  final List<double> activityBars;
  final int messageCount;
  final int rank;
}

/// Editorial quote item for `ShioriQuoteCard`.
class ShowcaseQuote {
  const ShowcaseQuote({
    required this.id,
    required this.quote,
    required this.author,
    required this.role,
    required this.timestamp,
    required this.commentary,
    required this.stampLabel,
  });

  final String id;
  final String quote;
  final String author;
  final String role;
  final String timestamp;
  final String commentary;
  final String stampLabel;
}

/// Editorial FAQ item for `ShioriCollapsible`.
class ShowcaseFaq {
  const ShowcaseFaq({
    required this.index,
    required this.question,
    required this.subtitle,
    required this.answer,
  });

  final String index;
  final String question;
  final String subtitle;
  final String answer;
}

abstract final class ShowcaseData {
  static const List<ShowcaseSeedSwatch> seedSwatches = <ShowcaseSeedSwatch>[
    ShowcaseSeedSwatch(
      name: '朱砂',
      hex: '#B83B3B',
      color: Color(0xFFB83B3B),
      note: '传统篆刻印泥红',
    ),
    ShowcaseSeedSwatch(
      name: '群青',
      hex: '#186DB0',
      color: Color(0xFF186DB0),
      note: '晴朗夏日海风蓝',
    ),
    ShowcaseSeedSwatch(
      name: '琥珀',
      hex: '#C2852B',
      color: Color(0xFFC2852B),
      note: '夜幕下的向日葵金',
    ),
    ShowcaseSeedSwatch(
      name: '翠玉',
      hex: '#1E9E96',
      color: Color(0xFF1E9E96),
      note: '数字杂志清透青',
    ),
    ShowcaseSeedSwatch(
      name: '藤紫',
      hex: '#6D54A3',
      color: Color(0xFF6D54A3),
      note: '黄昏暮色紫藤花',
    ),
    ShowcaseSeedSwatch(
      name: '樱粉',
      hex: '#D65C82',
      color: Color(0xFFD65C82),
      note: '四月微风晚樱色',
    ),
    ShowcaseSeedSwatch(
      name: '苔绿',
      hex: '#3E6B48',
      color: Color(0xFF3E6B48),
      note: '雨后庭院青苔色',
    ),
    ShowcaseSeedSwatch(
      name: '松烟',
      hex: '#24262A',
      color: Color(0xFF24262A),
      note: '古法松烟墨黑',
    ),
  ];

  // --- Console Dashboard Data (AstrBot Daily Report) ---

  static const List<String> chartLabels = <String>[
    '00:00',
    '02:00',
    '04:00',
    '06:00',
    '08:00',
    '10:00',
    '12:00',
    '14:00',
    '16:00',
    '18:00',
    '20:00',
    '22:00',
    '23:59',
  ];

  static const List<double> messageTrend = <double>[
    48,
    24,
    12,
    19,
    56,
    118,
    146,
    132,
    108,
    138,
    168,
    154,
    105,
  ];

  /// Token consumption represented in hundreds (×100) so both series share
  /// a harmonious visual axis.
  static const List<double> tokenTrendHundreds = <double>[
    38,
    18,
    9,
    15,
    42,
    96,
    122,
    115,
    89,
    112,
    151,
    136,
    94,
  ];

  static const List<ShioriProportionSegment> topicDistribution =
      <ShioriProportionSegment>[
        ShioriProportionSegment(
          label: 'Flutter 与动效',
          value: 468,
          description: '探讨 Impeller 圆角超椭圆渲染与弹簧阻尼曲线调优。',
        ),
        ShioriProportionSegment(
          label: '书籍与摄影',
          value: 312,
          description: '交换银河铁道之夜读后感、胶片显影与书店探店照片。',
        ),
        ShioriProportionSegment(
          label: '日常茶话',
          value: 286,
          description: '午休咖啡、窗外云色以及关于晚饭的友善争论。',
        ),
        ShioriProportionSegment(
          label: '模型调优',
          value: 214,
          description: '对比长上下文摘要 prompt 模板与聚类阈值稳定性。',
        ),
        ShioriProportionSegment(
          label: '其他灵感',
          value: 148,
          description: '零碎音乐推荐、字体衬线观察与凌晨备忘录。',
        ),
      ];

  static const List<ShioriProportionSegment> modelUsage =
      <ShioriProportionSegment>[
        ShioriProportionSegment(
          label: '摘要主模型',
          value: 11200,
          description: '承担话题聚类、标题润色与金句甄别。',
        ),
        ShioriProportionSegment(
          label: '向量检索',
          value: 4300,
          description: '对 1,428 条消息执行语义切片与近邻去重。',
        ),
        ShioriProportionSegment(
          label: '画像精炼',
          value: 2900,
          description: '总结群友语言风格、关键词与活跃时间节律。',
        ),
      ];

  static const List<ShioriPipelineStage> completedPipelineStages =
      <ShioriPipelineStage>[
        ShioriPipelineStage(
          id: 'ingest',
          title: '消息采集与去噪',
          subtitle: '过滤表情包回声、系统提醒与重复转发。',
          status: ShioriStageStatus.completed,
          durationLabel: '0.4s',
          tokenLabel: '0 tok',
          progress: 1.0,
          logs: <String>[
            '[00:00.08] connected group=starlight-tea-room window=24h',
            '[00:00.21] fetched 1,612 raw messages from local ring buffer',
            '[00:00.34] dropped 184 noise frames (stickers/echo/commands)',
            '[00:00.40] normalized 1,428 utterances -> ready',
          ],
        ),
        ShioriPipelineStage(
          id: 'cluster',
          title: '话题聚类与摘要',
          subtitle: '基于语义密度切分 9 个主题并生成文学化标题。',
          status: ShioriStageStatus.completed,
          durationLabel: '1.2s',
          tokenLabel: '9.6k tok',
          progress: 1.0,
          logs: <String>[
            '[00:00.46] embedding batch=12 dim=1024 elapsed=320ms',
            '[00:00.91] hdbscan discovered 9 coherent clusters (silhouette=0.71)',
            '[00:01.38] drafted editorial summaries & reading highlights',
            '[00:01.60] cluster stage finalized cleanly',
          ],
        ),
        ShioriPipelineStage(
          id: 'persona',
          title: '群友画像建模',
          subtitle: '描绘 24 小时发言节律、称号授予与语言气质。',
          status: ShioriStageStatus.completed,
          durationLabel: '0.9s',
          tokenLabel: '5.4k tok',
          progress: 1.0,
          logs: <String>[
            '[00:01.68] aggregated hourly rhythm bins for 64 active members',
            '[00:02.12] ranked top contributors: 星野, 深海观测员, 白昼行者',
            '[00:02.50] generated trait tags & epithets without stereotyping',
          ],
        ),
        ShioriPipelineStage(
          id: 'render',
          title: '金句萃取与排版',
          subtitle: '加盖朱砂印章，渲染为和纸宣纸风格群聊日报。',
          status: ShioriStageStatus.completed,
          durationLabel: '0.7s',
          tokenLabel: '3.4k tok',
          progress: 1.0,
          logs: <String>[
            '[00:02.58] scored 42 candidate quotes for literary resonance',
            '[00:02.94] attached vermilion hanko badges & critic notes',
            '[00:03.20] snapshot exported -> shiori-digest-2026-12-25',
          ],
        ),
      ];

  static const List<ShowcaseTopic> topics = <ShowcaseTopic>[
    ShowcaseTopic(
      id: 't1',
      tag: '动效物理',
      title: '为何弹簧阻尼比固定曲线更像真实纸张？',
      summary:
          '从速度耦合形变聊到阻尼比 0.76–0.84 的微妙手感：不夸张回弹、又能承接拖拽惯性的滑块，才会让人忍不住多点两下。',
      heat: '高热 · 468 条',
      participants: 24,
      peakWindow: '20:10 – 22:35',
      tone: ShioriBadgeTone.secondary,
    ),
    ShowcaseTopic(
      id: 't2',
      tag: '字形观察',
      title: '中日混排里衬线标题与等宽数字的秩序感',
      summary:
          '对比 Shippori Mincho B1 与 Noto Serif SC 在 36px 以上的笔锋收束，并确认 tabular figures 是仪表盘拒绝抖动的关键。',
      heat: '精选 · 312 条',
      participants: 19,
      peakWindow: '12:05 – 14:20',
      tone: ShioriBadgeTone.info,
    ),
    ShowcaseTopic(
      id: 't3',
      tag: '夜读笔记',
      title: '在没有太阳的深夜重读《银河铁道之夜》',
      summary:
          '大家各自贴出最喜欢的章节摘录与窗外夜色，讨论如何用留白和低饱和色阶在暗色界面里保留温暖而非压抑。',
      heat: '共鸣 · 286 条',
      participants: 16,
      peakWindow: '22:40 – 00:15',
      tone: ShioriBadgeTone.primary,
    ),
    ShowcaseTopic(
      id: 't4',
      tag: '工程架构',
      title: '彻底告别 Material 依赖的纯自绘组件边界',
      summary:
          '梳理只依赖 widgets/painting/physics 的设计收益：更小的树体积、统一的 G2 超椭圆语言，以及不再被默认涟漪打断的阅读感。',
      heat: '讨论 · 214 条',
      participants: 13,
      peakWindow: '10:15 – 11:40',
      tone: ShioriBadgeTone.success,
    ),
  ];

  static const List<ShowcasePersona> personas = <ShowcasePersona>[
    ShowcasePersona(
      name: '星野',
      title: '深夜排版师',
      summary:
          '常在 22 点后出没，总能精准捕捉一像素的对齐偏差。说话像在书签背面留批注，简短克制却总能点醒整个话题。',
      traits: <String>['细节控', '衬线爱好', '夜猫子'],
      activityBars: <double>[
        0.52, 0.24, 0.08, 0.04, 0.08, 0.16, 0.30, 0.26, 0.34, 0.42, 0.48, 0.56,
        0.40, 0.35, 0.44, 0.52, 0.60, 0.68, 0.72, 0.84, 0.96, 1.0, 0.88, 0.64,
      ],
      messageCount: 284,
      rank: 1,
    ),
    ShowcasePersona(
      name: '深海观测员',
      title: '动效物理学者',
      summary:
          '热衷于把每一次滑动都拆解成刚度与阻尼方程。偶尔在午休贴出一段漂亮的贝塞尔曲线草图，引发全群热烈围观。',
      traits: <String>['弹簧物理', '数据控', '冷静派'],
      activityBars: <double>[
        0.16, 0.06, 0.02, 0.02, 0.12, 0.28, 0.42, 0.56, 0.78, 0.86, 0.92, 0.74,
        0.58, 0.80, 0.98, 0.84, 0.68, 0.52, 0.46, 0.38, 0.30, 0.22, 0.18, 0.14,
      ],
      messageCount: 219,
      rank: 2,
    ),
    ShowcasePersona(
      name: '白昼行者',
      title: '胶片与茶话家',
      summary:
          '把普通工作日也拍出夏日海风般的透明度。总是在午后分享一杯手冲或一张晴空，是群聊情绪稳定而明亮的锚点。',
      traits: <String>['胶片摄影', '书摘收藏', '温暖系'],
      activityBars: <double>[
        0.04, 0.02, 0.0, 0.04, 0.24, 0.48, 0.64, 0.82, 0.90, 0.96, 0.88, 0.76,
        0.92, 1.0, 0.84, 0.72, 0.66, 0.58, 0.48, 0.36, 0.22, 0.12, 0.06, 0.04,
      ],
      messageCount: 176,
      rank: 3,
    ),
  ];

  static const List<ShowcaseQuote> quotes = <ShowcaseQuote>[
    ShowcaseQuote(
      id: 'q1',
      quote: '好的界面不该催促你去点击，而应像一张铺开的和纸，让你在阅读第一行时就感到安静。',
      author: '星野',
      role: '深夜排版师',
      timestamp: '22:18',
      commentary: '在满屏高饱和通知的时代，能把“呼吸感”写进底层 surface token 里，本身就是难得的温柔。',
      stampLabel: '金句',
    ),
    ShowcaseQuote(
      id: 'q2',
      quote: '物理动效不是装饰，而是给数字世界补上一点重量——让每一次切换都像合上书页，而不是闪断电源。',
      author: '深海观测员',
      role: '动效物理学者',
      timestamp: '15:42',
      commentary: '当分段控件开始跟随手指速度拉伸时，整个群聊突然安静了三秒，然后统一发出了“好丝滑”。',
      stampLabel: '锐评',
    ),
  ];

  // --- Digital Garden Data (HelianNuits Literary Blog) ---

  static const List<ShowcaseChapter> chapters = <ShowcaseChapter>[
    ShowcaseChapter(
      numeral: 'I',
      title: '夜晚的向日葵',
      subtitle: '没有太阳，有一点点星光，活着就足够了。',
      date: '2026 · 01',
      readingTime: '6 分钟',
      tag: '星夜随笔',
      excerpt:
          '窗外的路灯把微小的尘埃照成金色。我们总以为向日葵只在正午抬头，却忘了在最安静的夜里，它也能凭着记忆里那一点点光，静静朝向东方。',
    ),
    ShowcaseChapter(
      numeral: 'II',
      title: '我只想拥抱她',
      subtitle: '在风起之前，把未说完的名字折成书签。',
      date: '2026 · 03',
      readingTime: '5 分钟',
      tag: '旧信笺',
      excerpt:
          '有些念头像压在精装书里的干花，平时几乎忘了它的存在；直到某天翻回那一页，才发现纸背仍留着一点淡淡的、不肯褪去的温度。',
    ),
    ShowcaseChapter(
      numeral: 'III',
      title: '文学少女与化学少女',
      subtitle: '隐喻与分子式，在同一个下午共享一张木桌。',
      date: '2026 · 06',
      readingTime: '8 分钟',
      tag: '对谈录',
      excerpt:
          '左边摊开的是泛黄的短篇集，右边是整齐列着滴定曲线的实验册。她们谈论雨水为什么有气味，也谈论排版里的留白到底算不算一种化学平衡。',
    ),
    ShowcaseChapter(
      numeral: 'IV',
      title: '西哈诺',
      subtitle: '把最诚恳的话藏在月光下，替别人也替自己写诗。',
      date: '2026 · 09',
      readingTime: '7 分钟',
      tag: '戏剧札记',
      excerpt:
          '羽饰依然挺立，墨水已经干透。真正动人的从来不是华丽辞藻本身，而是明知可能不被署名的那份克制与骄傲。',
    ),
    ShowcaseChapter(
      numeral: 'V',
      title: '银河铁道之夜',
      subtitle: '车票是微弱的星屑，终点写在下一页的扉页上。',
      date: '2026 · 12',
      readingTime: '9 分钟',
      tag: '终章',
      excerpt:
          '列车驶过天鹅座的湿地，车厢里的灯火显得柔和而遥远。愿每一个在深夜写下代码或文字的人，都能在下一站遇见澄澈的黎明。',
    ),
  ];

  static const String dartSampleCode = '''import 'package:flutter/widgets.dart';
import 'package:shiori_ui/shiori_ui.dart';

class DailyDigestApp extends StatelessWidget {
  const DailyDigestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ShioriApp(
      title: '栞 · 每日书摘',
      theme: ShioriThemeData.fromPreset(
        ShioriThemePreset.washi,
        usePaperGrain: true,
        useGlassChrome: true,
      ),
      home: ShioriScaffold(
        appBar: const ShioriAppBar(showThemeToggle: true),
        body: ShioriCard(
          showBookmark: true,
          bookmarked: true,
          child: ShioriBrushText('一页纸墨，一眼看懂'),
        ),
      ),
    );
  }
}''';

  static const String diffSampleCode = '''@@ -1,10 +1,11 @@
-import 'package:flutter/material.dart';
+import 'package:flutter/widgets.dart';
+import 'package:shiori_ui/shiori_ui.dart';

 class MyApp extends StatelessWidget {
   @override
   Widget build(BuildContext context) {
-    return MaterialApp(
-      theme: ThemeData.light(useMaterial3: true),
-      home: Scaffold(body: Card(child: Text('Hello'))),
+    return ShioriApp(
+      theme: ShioriThemeData.fromPreset(ShioriThemePreset.washi),
+      home: const ShioriScaffold(body: ShioriCard(child: Text('栞'))),
     );
   }
 }''';

  static const List<double> audioWaveform = <double>[
    0.22, 0.34, 0.46, 0.28, 0.52, 0.68, 0.58, 0.38, 0.64, 0.86, 0.94, 0.72,
    0.54, 0.42, 0.68, 0.90, 0.78, 0.60, 0.48, 0.74, 0.96, 0.82, 0.56, 0.44,
    0.52, 0.38, 0.28, 0.18,
  ];

  static const List<ShowcaseFaq> faqs = <ShowcaseFaq>[
    ShowcaseFaq(
      index: '01',
      question: '为什么 Shiori UI 完全不依赖 package:flutter/material.dart？',
      subtitle: 'Pure widgets + painting + physics architecture',
      answer:
          '因为文学感与触觉秩序需要从第一层表面、焦点环、按压反馈与排版行高开始重新定义。脱离 Material 后，没有多余涟漪和默认色板侵入，G2 连续曲率圆角与嵌套表面层级在所有平台都能保持一致。',
    ),
    ShowcaseFaq(
      index: '02',
      question: '如何在自己的项目中切换 6 套封面主题或自定义种子色？',
      subtitle: 'ShioriThemeData.fromPreset & fromSeed',
      answer:
          '只需向 ShioriApp 传入 ShioriThemeData.fromPreset(ShioriThemePreset.atri) 或 ShioriThemeData.fromSeed(seedColor: ..., style: ShioriColorStyle.tinted)。配合 ShioriThemeCrossFade 的 revealOrigin，还能得到从点击位置绽开的圆形虹膜转场。',
    ),
    ShowcaseFaq(
      index: '03',
      question: '暗色模式下为什么卡片不会“塌陷进黑洞”？',
      subtitle: 'Automatic ShioriSurfaceScope stepping',
      answer:
          'ShioriSurface 通过 InheritedWidget 自动传递层级（page → card → block → inset）。在暗色主题里，每一层都会比外层轻微抬升亮度并保留顶部高光边，让信息结构无需粗重描边也能层次分明。',
    ),
    ShowcaseFaq(
      index: '04',
      question: '和纸纹理和光学毛玻璃会不会拖慢帧率？',
      subtitle: 'Cached procedural texture & graceful fallback',
      answer:
          'ShioriPaperGrain 仅在首次初始化时生成一张 96×96 无缝宣纸纤维纹理并全局复用，运行时零 ticker。你也可以通过 ShioriGlassScope 或主题开关随时关闭毛玻璃，组件会自动平滑退化为高质感不透明纸面。',
    ),
  ];
}
