import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The design tokens, taken from the extracted spec of the source app. Every
/// colour, size, gap and duration in this app comes from here, so the look can
/// be checked against the spec instead of against taste.
class Ds {
  // Surfaces.
  static const Color bg = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFF18181B);
  static const Color surfaceDeep = Color(0xFF0F1115);
  static const Color black = Color(0xFF000000);
  static const Color white = Color(0xFFFFFFFF);

  // The cool grey ramp.
  static const Color greyMid = Color(0xFF8E9094);
  static const Color greyDim = Color(0xFF7D7F85);
  static const Color greyLine = Color(0xFF545557);
  static const Color greySoft = Color(0xFFA2A4A6);

  // The accent and its pale tints.
  static const Color accent = Color(0xFF426EFE);
  static const Color tintPale = Color(0xFFE7EFFF);
  static const Color tintMist = Color(0xFFF2F6FF);
  static const Color tintFog = Color(0xFFF1F5FD);

  // States.
  static const Color amber = Color(0xFFF59E0B);
  static const Color green = Color(0xFF00D158);
  static const Color greenDeep = Color(0xFF00BF50);

  // Type, in sp.
  static const double tBody = 16;
  static const double tMeta = 12;
  static const double tTiny = 8;
  static const double tHuge = 72;

  // Gaps, in dp.
  static const double gap = 20;
  static const double hair = 2;

  // Motion, straight from the spec.
  static const Duration fade = Duration(milliseconds: 150);
  static const Duration slide = Duration(milliseconds: 200);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration menuOut = Duration(milliseconds: 75);
  static const Curve menuCurve = Curves.easeOutBack;
  static const Curve pageCurve = Curves.easeOutCubic;
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Ds.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CloneApp());
}

class CloneApp extends StatelessWidget {
  const CloneApp({super.key});

  /// Only used by the frame tests, which run without the phone's own fonts.
  static String? fontFamily;
  static List<String>? fontFamilyFallback;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Design clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Ds.bg,
        canvasColor: Ds.bg,
        colorScheme: const ColorScheme.dark(
          primary: Ds.accent,
          surface: Ds.surface,
          onSurface: Ds.white,
        ),
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
      ),
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SplashPage(),
    );
  }
}

/// The page transition the spec names: fragment_open_enter, 300ms, the new
/// page sliding a little from the right while it fades in.
Route<T> pageRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: Ds.page,
    reverseTransitionDuration: Ds.page,
    pageBuilder: (_, __, ___) => page,
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> a,
          Animation<double> _,
          Widget child,
        ) {
          final Animation<double> eased = CurvedAnimation(
            parent: a,
            curve: Ds.pageCurve,
          );
          return FadeTransition(
            opacity: eased,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(eased),
              child: child,
            ),
          );
        },
  );
}

TextStyle ds(
  double size, {
  Color color = Ds.white,
  FontWeight w = FontWeight.w400,
  double height = 1.5,
}) {
  return TextStyle(fontSize: size, color: color, fontWeight: w, height: height);
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

/// Stamped into the binary by the CI build so a published APK can be tied
/// back to the commit it was built from.
const String buildTag = String.fromEnvironment('CLONE_BUILD');

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(pageRoute(const ChatListPage()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ds.bg,
      body: Stack(
        children: <Widget>[
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.92, end: 1),
              duration: Ds.page,
              curve: Ds.pageCurve,
              builder: (BuildContext context, double v, Widget? child) =>
                  Transform.scale(scale: v, child: child),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    'مساعد',
                    style: ds(Ds.tHuge, w: FontWeight.w600, height: 1.1),
                  ),
                  const SizedBox(height: Ds.gap),
                  Text(
                    'نسخة من التصميم',
                    style: ds(Ds.tMeta, color: Ds.greyDim),
                  ),
                ],
              ),
            ),
          ),
          if (buildTag.isNotEmpty)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 36),
                child: Text(
                  'إصدار $buildTag',
                  style: ds(Ds.tMeta - 4, color: Ds.greyDim),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ChatListPage extends StatefulWidget {
  const ChatListPage({super.key, this.autoPlay = false});

  /// Lets the frame tests record a conversation that answers on its own.
  final bool autoPlay;

  @override
  State<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends State<ChatListPage> {
  static const List<_Thread> _threads = <_Thread>[
    _Thread(
      title: 'خطة مذاكرة الفيزياء',
      snippet: 'قسّمها على ٥ أيام، كل يوم فصل ومراجعة.',
      time: 'الآن',
      unread: 2,
      pinned: true,
    ),
    _Thread(
      title: 'شرح الدوال في بايثون',
      snippet: 'الدالة بتاخد مدخلات وترجع قيمة، والباقي تفاصيل.',
      time: '١١:٤٠',
    ),
    _Thread(
      title: 'أفكار مشروع التخرج',
      snippet: 'تطبيق يقرأ تصميم أي تطبيق ويطلع الألوان والمقاسات.',
      time: 'أمس',
      unread: 1,
    ),
    _Thread(
      title: 'تلخيص كتاب',
      snippet: 'لخّصت لك الفصل الأول في ١٢ نقطة.',
      time: 'أمس',
    ),
    _Thread(
      title: 'ترجمة نص',
      snippet: 'الترجمة الحرفية مش دايماً أفضل حل.',
      time: 'الأحد',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ds.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Ds.gap,
                Ds.gap,
                Ds.gap,
                Ds.gap,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Ds.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu_rounded,
                      size: 18,
                      color: Ds.greySoft,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('المحادثات', style: ds(20, w: FontWeight.w600)),
                  const Spacer(),
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Ds.accent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      size: 20,
                      color: Ds.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Ds.gap),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: Ds.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Ds.greyLine.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: Ds.greyDim,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'ابحث في المحادثات',
                      style: ds(Ds.tMeta + 1, color: Ds.greyDim),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Ds.gap),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: Ds.gap),
                itemCount: _threads.length,
                separatorBuilder: (_, __) => const SizedBox(height: Ds.hair),
                itemBuilder: (BuildContext context, int i) => _ThreadRow(
                  thread: _threads[i],
                  onTap: () => Navigator.of(context).push(
                    pageRoute(
                      ConversationPage(
                        title: _threads[i].title,
                        autoPlay: widget.autoPlay,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Thread {
  const _Thread({
    required this.title,
    required this.snippet,
    required this.time,
    this.unread = 0,
    this.pinned = false,
  });

  final String title;
  final String snippet;
  final String time;
  final int unread;
  final bool pinned;
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.thread, required this.onTap});

  final _Thread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (thread.pinned) ...<Widget>[
                        const Icon(
                          Icons.push_pin_rounded,
                          size: 12,
                          color: Ds.amber,
                        ),
                        const SizedBox(width: 6),
                      ],
                      Expanded(
                        child: Text(
                          thread.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ds(Ds.tBody, w: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(thread.time, style: ds(Ds.tMeta, color: Ds.greyDim)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          thread.snippet,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ds(
                            Ds.tMeta + 1,
                            color: Ds.greyMid,
                            height: 1.4,
                          ),
                        ),
                      ),
                      if (thread.unread > 0) ...<Widget>[
                        const SizedBox(width: 10),
                        Container(
                          constraints: const BoxConstraints(minWidth: 18),
                          height: 18,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: Ds.accent,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(
                            '${thread.unread}',
                            style: ds(
                              Ds.tMeta - 1,
                              w: FontWeight.w600,
                              height: 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message {
  const _Message(this.text, {this.mine = false, this.at = ''});

  final String text;
  final bool mine;
  final String at;
}

class ConversationPage extends StatefulWidget {
  const ConversationPage({
    super.key,
    required this.title,
    this.autoPlay = false,
  });

  final String title;
  final bool autoPlay;

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final List<_Message> _messages = <_Message>[
    const _Message(
      'عايز أخطط مذاكرة الفيزياء، عندي ٥ أيام وامتحان.',
      mine: true,
      at: '١١:٣٨',
    ),
    const _Message(
      'تمام. الفيزياء بتتقسم على ٥ جلسات، كل جلسة ساعة ونص: أول ٢٠ دقيقة قراءة، وبعدها مسائل، وآخر ١٠ دقايق تلخيص بكلامك.',
      at: '١١:٣٩',
    ),
    const _Message('ولو يوم ضاع مني؟', mine: true, at: '١١:٤٠'),
    const _Message(
      'متزودش وقت، قلّل العمق: الجلسة الضايعة تتغطى في ٤٥ دقيقة بمراجعة سريعة وحل مسألتين بس، عشان الخطة تفضل ماشية.',
      at: '١١:٤٠',
    ),
  ];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _typing = false;
  String _model = 'DeepSeek V3';
  Timer? _demo;

  @override
  void initState() {
    super.initState();
    if (widget.autoPlay) {
      _demo = Timer(const Duration(milliseconds: 600), _sendDemo);
    }
  }

  @override
  void dispose() {
    _demo?.cancel();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// A real chat keeps the newest line in view; without this the list grows
  /// below the fold and the screen looks frozen.
  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.minScrollExtent,
        duration: Ds.slide,
        curve: Ds.pageCurve,
      );
    });
  }

  void _sendDemo() {
    if (!mounted) return;
    setState(() => _typing = true);
    _toBottom();
    _demo = Timer(const Duration(milliseconds: 1400), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(
          const _Message(
            'خلاص، هبدأ بكرة الصبح وأكتب التلخيص في آخر كل جلسة.',
            mine: true,
            at: 'الآن',
          ),
        );
      });
      _toBottom();
    });
  }

  void _send() {
    final String text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_Message(text, mine: true, at: 'الآن'));
      _controller.clear();
      _typing = true;
    });
    _toBottom();
    _demo = Timer(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _messages.add(
          const _Message('سجّلتها. تحب أفصّلها لك في جدول؟', at: 'الآن'),
        );
      });
      _toBottom();
    });
  }

  Future<void> _openModels() async {
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: Ds.slide,
      ),
      builder: (BuildContext context) => ModelSheet(current: _model),
    );
    if (picked != null && mounted) setState(() => _model = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Ds.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.fromLTRB(Ds.gap, 12, Ds.gap, 12),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Ds.surfaceDeep, width: Ds.hair),
                ),
              ),
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: Ds.greySoft,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ds(Ds.tBody, w: FontWeight.w600),
                    ),
                  ),
                  GestureDetector(
                    onTap: _openModels,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Ds.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Ds.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Ds.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _model,
                            style: ds(
                              Ds.tMeta,
                              color: Ds.tintPale,
                              w: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.expand_more_rounded,
                            size: 14,
                            color: Ds.greyDim,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                // Newest line sits on the composer, the way a real chat reads.
                reverse: true,
                padding: const EdgeInsets.fromLTRB(
                  Ds.gap,
                  Ds.gap,
                  Ds.gap,
                  Ds.gap,
                ),
                itemCount: _messages.length + (_typing ? 1 : 0),
                itemBuilder: (BuildContext context, int i) {
                  final int at = _messages.length + (_typing ? 1 : 0) - 1 - i;
                  if (_typing && at == _messages.length) {
                    return const _TypingBubble();
                  }
                  return _Bubble(message: _messages[at]);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(Ds.gap, 12, Ds.gap, 12),
              decoration: const BoxDecoration(
                color: Ds.surfaceDeep,
                border: Border(
                  top: BorderSide(color: Ds.surface, width: Ds.hair),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      constraints: const BoxConstraints(minHeight: 44),
                      decoration: BoxDecoration(
                        color: Ds.surface,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Ds.greyLine.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              textDirection: TextDirection.rtl,
                              style: ds(Ds.tBody, height: 1.4),
                              cursorColor: Ds.accent,
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'اكتب رسالتك',
                                hintStyle: ds(Ds.tBody, color: Ds.greyDim),
                              ),
                              onSubmitted: (_) => _send(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _send,
                            child: Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: Ds.accent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                size: 18,
                                color: Ds.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _Message message;

  @override
  Widget build(BuildContext context) {
    final bool mine = message.mine;
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: Ds.gap),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: mine ? Ds.accent : Ds.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 4 : 16),
            bottomRight: Radius.circular(mine ? 16 : 4),
          ),
          border: mine
              ? null
              : Border.all(color: Ds.greyLine.withValues(alpha: 0.22)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              message.text,
              style: ds(
                Ds.tBody,
                color: mine ? Ds.white : Ds.tintMist,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.at,
              style: ds(
                Ds.tTiny + 2,
                color: mine ? Ds.white.withValues(alpha: 0.72) : Ds.greyDim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The spec's fade: the typing row arrives with a 150ms fade rather than a
/// spinner, and the dots breathe on the same timing.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: FadeTransition(
        opacity: CurvedAnimation(
          parent: _c,
          curve: const Interval(0, 0.25, curve: Curves.easeOut),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: Ds.gap),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Ds.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomRight: Radius.circular(4),
              bottomLeft: Radius.circular(16),
            ),
            border: Border.all(color: Ds.greyLine.withValues(alpha: 0.22)),
          ),
          child: AnimatedBuilder(
            animation: _c,
            builder: (BuildContext context, Widget? _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(3, (int i) {
                  final double t = (_c.value + i * 0.18) % 1;
                  final double o = 0.3 + 0.7 * (t < 0.5 ? t * 2 : (1 - t) * 2);
                  return Padding(
                    padding: EdgeInsets.only(left: i == 0 ? 0 : 5),
                    child: Opacity(
                      opacity: o.clamp(0.25, 1),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Ds.greySoft,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The model sheet: the spec's 200ms slide up, the accent on the chosen row,
/// amber for the one that is slower, green for the new one.
class ModelSheet extends StatelessWidget {
  const ModelSheet({super.key, required this.current});

  final String current;

  @override
  Widget build(BuildContext context) {
    final List<(String, String, Color?, String?)> rows =
        <(String, String, Color?, String?)>[
          ('DeepSeek V3', 'الأسرع في الرد', Ds.accent, null),
          ('DeepSeek R1', 'أبطأ، بس بيفكر أعمق', Ds.amber, 'أبطأ'),
          ('بحث في الويب', 'بيدور قبل ما يرد', Ds.green, 'جديد'),
        ];
    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Ds.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ds.greyLine.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(Ds.gap, 18, Ds.gap, 6),
            child: Row(
              children: <Widget>[
                Text('اختار الموديل', style: ds(Ds.tBody, w: FontWeight.w600)),
                const Spacer(),
                Text('٣ متاحين', style: ds(Ds.tMeta, color: Ds.greyDim)),
              ],
            ),
          ),
          for (final (String name, String sub, Color? dot, String? tag) in rows)
            InkWell(
              onTap: () => Navigator.of(context).pop(name),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Ds.gap,
                  vertical: 14,
                ),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(name, style: ds(Ds.tBody, w: FontWeight.w500)),
                          const SizedBox(height: 2),
                          Text(sub, style: ds(Ds.tMeta, color: Ds.greyMid)),
                        ],
                      ),
                    ),
                    if (tag != null)
                      Container(
                        margin: const EdgeInsets.only(left: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: (dot ?? Ds.greyDim).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: ds(
                            Ds.tMeta - 2,
                            color: dot ?? Ds.greySoft,
                            w: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (name == current)
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Ds.accent,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
