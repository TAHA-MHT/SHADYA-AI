import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:video_player/video_player.dart';

/// Shadya AI — assistant vocal. Aucun fichier à télécharger, aucun bouton technique.
/// Utilisation :
///   Navigator.of(context).push(MaterialPageRoute(builder: (_) => ShadyaAiScreen(
///     actions: {'scan': () => ..., 'diploma': () => ..., 'history': () => ...},
///     brain: (text, lang) async => reponseDeVotreServiceIA,   // facultatif
///   )));

enum AiState { idle, listening, thinking, speaking, error }

/// Cerveau facultatif : branchez ici votre service d'IA (renvoyez null si pas de réponse).
typedef AiBrain = Future<String?> Function(String text, String lang);

const _txt = <String, Map<String, String>>{
  'fr': {
    'idle': 'Appuyez pour parler', 'listening': 'Je vous écoute…', 'thinking': 'Je réfléchis…', 'speaking': 'Je réponds…',
    'greet': 'Bonjour, je suis Shadya. Comment puis-je vous aider ?',
    'unknown': "Je n'ai pas compris. Vous pouvez dire : scanner un billet.",
    'noSpeech': "Je n'ai rien entendu. Appuyez sur le micro et réessayez.",
    'micDenied': "Le micro n'est pas autorisé. Autorisez-le dans les réglages du téléphone.",
    'open_scan': "Très bien, j'ouvre le scanner de billets.", 'open_diploma': "D'accord, j'ouvre la vérification des diplômes.",
    'open_history': "Voici votre historique.", 'open_id': "D'accord, j'ouvre les pièces d'identité.",
    'help': 'Je peux scanner un billet, vérifier un diplôme ou ouvrir votre historique.',
    'c_scan': 'Scanner un billet', 'c_diploma': 'Vérifier un diplôme', 'c_history': 'Historique',
    'ai_label': 'Assistant virtuel (IA)', 'type': 'Écrire un message', 'hint': 'Votre question…', 'retry': 'Réessayer',
  },
  'en': {
    'idle': 'Tap to speak', 'listening': "I'm listening…", 'thinking': 'Thinking…', 'speaking': 'Answering…',
    'greet': 'Hello, I am Shadya. How can I help you?',
    'unknown': "I didn't understand. You can say: scan a banknote.",
    'noSpeech': "I didn't hear anything. Tap the microphone and try again.",
    'micDenied': 'Microphone access is off. Allow it in the phone settings.',
    'open_scan': 'Sure, opening the banknote scanner.', 'open_diploma': 'Okay, opening diploma verification.',
    'open_history': 'Here is your history.', 'open_id': 'Okay, opening identity documents.',
    'help': 'I can scan a banknote, check a diploma or open your history.',
    'c_scan': 'Scan a banknote', 'c_diploma': 'Check a diploma', 'c_history': 'History',
    'ai_label': 'Virtual assistant (AI)', 'type': 'Type a message', 'hint': 'Your question…', 'retry': 'Retry',
  },
  'ar': {
    'idle': 'اضغط للتحدث', 'listening': 'أنا أستمع…', 'thinking': 'أفكر…', 'speaking': 'أجيب…',
    'greet': 'مرحباً، أنا شادية. كيف يمكنني مساعدتك؟',
    'unknown': 'لم أفهم. يمكنك أن تقول: افحص ورقة نقدية.',
    'noSpeech': 'لم أسمع شيئاً. اضغط على الميكروفون وحاول مرة أخرى.',
    'micDenied': 'الميكروفون غير مسموح. اسمح به من إعدادات الهاتف.',
    'open_scan': 'حسناً، سأفتح ماسح الأوراق النقدية.', 'open_diploma': 'حسناً، سأفتح التحقق من الشهادات.',
    'open_history': 'هذا هو سجلك.', 'open_id': 'حسناً، سأفتح وثائق الهوية.',
    'help': 'يمكنني فحص ورقة نقدية أو التحقق من شهادة أو فتح السجل.',
    'c_scan': 'افحص ورقة نقدية', 'c_diploma': 'تحقق من شهادة', 'c_history': 'السجل',
    'ai_label': 'مساعد افتراضي (ذكاء اصطناعي)', 'type': 'اكتب رسالة', 'hint': 'سؤالك…', 'retry': 'إعادة المحاولة',
  },
};

const _kw = <String, List<String>>{
  'scan': ['scann', 'billet', 'banknote', 'scan', 'note', 'فحص', 'افحص', 'ورقة', 'عملة'],
  'diploma': ['diplôm', 'diplom', 'certificat', 'degree', 'certificate', 'شهادة', 'شهادات'],
  'history': ['histor', 'السجل', 'سجل'],
  'id': ['identité', 'identite', 'carte', 'passeport', 'passport', 'identity', 'هوية'],
  'help': ['aide', 'help', 'مساعدة', 'que peux', 'what can'],
};

String? _intent(String t) {
  final s = t.toLowerCase();
  for (final e in _kw.entries) {
    for (final k in e.value) {
      if (s.contains(k)) return e.key;
    }
  }
  return null;
}

class ShadyaAiScreen extends StatefulWidget {
  const ShadyaAiScreen({super.key, this.actions = const {}, this.brain});
  final Map<String, VoidCallback> actions;
  final AiBrain? brain;
  @override
  State<ShadyaAiScreen> createState() => _ShadyaAiScreenState();
}

class _ShadyaAiScreenState extends State<ShadyaAiScreen> with SingleTickerProviderStateMixin {
  final SpeechToText stt = SpeechToText();
  final FlutterTts tts = FlutterTts();
  late final AnimationController anim = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  AiState st = AiState.idle;
  String lang = 'fr', heard = '', answer = '';
  double level = 0, smooth = 0;
  bool ready = false;

  String t(String k) => _txt[lang]![k] ?? k;
  String get ttsLoc => {'fr': 'fr-FR', 'en': 'en-US', 'ar': 'ar'}[lang]!;
  String get sttLoc => {'fr': 'fr_FR', 'en': 'en_US', 'ar': 'ar_SA'}[lang]!;
  static const _accents = {
    AiState.idle: Color(0xFF2EE6B6),
    AiState.listening: Color(0xFF4DA8FF),
    AiState.thinking: Color(0xFFB58CFF),
    AiState.speaking: Color(0xFFFFC857),
    AiState.error: Color(0xFFFF6B6B),
  };
  Color get accent => _accents[st]!;

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    final p = await SharedPreferences.getInstance();
    lang = p.getString('ai_lang') ?? 'fr';
    await tts.awaitSpeakCompletion(true);
    await tts.setSpeechRate(0.45);
    if (!mounted) return;
    setState(() {});
    say(t('greet'));
  }

  @override
  void dispose() {
    anim.dispose();
    stt.cancel();
    tts.stop();
    super.dispose();
  }

  Future<void> say(String text, {bool err = false}) async {
    if (!mounted) return;
    setState(() {
      answer = text;
      st = err ? AiState.error : AiState.speaking;
    });
    try {
      await tts.stop();
      await tts.setLanguage(ttsLoc);
      await tts.speak(text);
    } catch (_) {}
    if (mounted && (st == AiState.speaking || st == AiState.error)) setState(() => st = AiState.idle);
  }

  Future<void> listen() async {
    HapticFeedback.mediumImpact();
    await tts.stop();
    try {
      if (!ready) {
        ready = await stt.initialize(
          onError: (e) {
            if (mounted && st == AiState.listening) say(t('noSpeech'), err: true);
          },
          onStatus: (s) {
            if ((s == 'done' || s == 'notListening') && st == AiState.listening) finish();
          },
        );
      }
    } catch (_) {
      ready = false;
    }
    if (!ready) return say(t('micDenied'), err: true);
    setState(() {
      heard = '';
      answer = '';
      st = AiState.listening;
    });
    await stt.listen(
      localeId: sttLoc,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      onSoundLevelChange: (l) => level = ((l + 2) / 12).clamp(0.0, 1.0),
      onResult: (r) {
        if (!mounted) return;
        setState(() => heard = r.recognizedWords);
        if (r.finalResult) finish();
      },
    );
  }

  void finish() {
    if (st != AiState.listening) return;
    final s = heard.trim();
    st = AiState.thinking; // empêche un second déclenchement
    if (s.isEmpty) {
      say(t('noSpeech'), err: true);
    } else {
      ask(s);
    }
  }

  Future<void> ask(String text) async {
    await stt.stop();
    setState(() {
      heard = text;
      st = AiState.thinking;
    });
    final it = _intent(text);
    if (it != null) {
      await say(t(it == 'help' ? 'help' : 'open_$it'));
      if (it != 'help') widget.actions[it]?.call();
      return;
    }
    String? r;
    try {
      r = await widget.brain?.call(text, lang);
    } catch (_) {}
    say(r ?? t('unknown'), err: r == null);
  }

  Future<void> typeMessage() async {
    final c = TextEditingController();
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF101B2C),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 18),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: c,
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontSize: 17),
              decoration: InputDecoration(hintText: t('hint'), hintStyle: const TextStyle(color: Colors.white38), border: InputBorder.none),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
          ),
          IconButton(icon: const Icon(Icons.arrow_upward_rounded, color: Color(0xFF2EE6B6)), onPressed: () => Navigator.pop(ctx, c.text)),
        ]),
      ),
    );
    if (text != null && text.trim().isNotEmpty) ask(text.trim());
  }

  void onMic() {
    if (st == AiState.listening) {
      stt.stop();
      finish();
    } else if (st == AiState.speaking) {
      tts.stop();
      setState(() => st = AiState.idle);
    } else if (st != AiState.thinking) {
      listen();
    }
  }

  Future<void> setLang(String l) async {
    final p = await SharedPreferences.getInstance();
    await p.setString('ai_lang', l);
    await tts.stop();
    setState(() {
      lang = l;
      answer = '';
      heard = '';
      st = AiState.idle;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = accent;
    final w = MediaQuery.of(context).size.width;
    final caption = st == AiState.listening && heard.isNotEmpty ? heard : t(st == AiState.error ? 'idle' : st.name);
    return Directionality(
      textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 600),
          decoration: BoxDecoration(
            gradient: RadialGradient(center: const Alignment(0, -0.45), radius: 1.2, colors: [a.withOpacity(.20), const Color(0xFF0B1626), const Color(0xFF060A12)], stops: const [0, .55, 1]),
          ),
          child: SafeArea(
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Row(children: [
                  IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20), onPressed: () => Navigator.of(context).maybePop()),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Shadya AI', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600, letterSpacing: .6)),
                    Text(t('ai_label'), style: const TextStyle(color: Colors.white38, fontSize: 11)),
                  ]),
                  const SizedBox(width: 8),
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: a, shape: BoxShape.circle, boxShadow: [BoxShadow(color: a, blurRadius: 8)])),
                  const Spacer(),
                  PopupMenuButton<String>(
                    color: const Color(0xFF101B2C),
                    icon: const Icon(Icons.language_rounded, color: Colors.white70),
                    onSelected: setLang,
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'fr', child: Text('Français', style: TextStyle(color: Colors.white))),
                      PopupMenuItem(value: 'en', child: Text('English', style: TextStyle(color: Colors.white))),
                      PopupMenuItem(value: 'ar', child: Text('العربية', style: TextStyle(color: Colors.white))),
                    ],
                  ),
                ]),
              ),
              Expanded(
                child: LayoutBuilder(builder: (_, cs) {
                  final fh = math.min(cs.maxHeight - 8, w * .80 * 1.25);
                  final fw = fh * .8;
                  return Center(
                    child: SizedBox(
                      width: fw,
                      height: fh,
                      child: _FaceStage(
                        state: st,
                        accent: a,
                        fallback: AnimatedBuilder(
                          animation: anim,
                          builder: (_, __) {
                            smooth += (level - smooth) * .18;
                            return CustomPaint(painter: _Orb(anim.value, smooth, st, a));
                          },
                        ),
                      ),
                    ),
                  );
                }),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Padding(
                  key: ValueKey(caption),
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Text(caption, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w300, height: 1.3)),
                ),
              ),
              const SizedBox(height: 14),
              if (answer.isNotEmpty && st != AiState.listening)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 22),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(.06), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white12)),
                  child: Text(answer, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4)),
                )
              else
                Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                  for (final k in const ['scan', 'diploma', 'history'])
                    ActionChip(
                      backgroundColor: Colors.white.withOpacity(.07),
                      side: const BorderSide(color: Colors.white12),
                      label: Text(t('c_$k'), style: const TextStyle(color: Colors.white70)),
                      onPressed: () => ask(t('c_$k')),
                    ),
                ]),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 26),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(iconSize: 28, tooltip: t('type'), icon: const Icon(Icons.keyboard_alt_outlined, color: Colors.white60), onPressed: typeMessage),
                  GestureDetector(
                    onTap: onMic,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, a.withOpacity(.65)]),
                        boxShadow: [BoxShadow(color: a.withOpacity(.55), blurRadius: 32, spreadRadius: 2)],
                      ),
                      child: Icon(st == AiState.listening || st == AiState.speaking ? Icons.stop_rounded : Icons.mic_rounded, size: 40, color: const Color(0xFF06101C)),
                    ),
                  ),
                  IconButton(iconSize: 28, tooltip: t('retry'), icon: const Icon(Icons.replay_rounded, color: Colors.white60), onPressed: answer.isEmpty ? null : () => say(answer)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// L'orbe lumineux qui remplace le visage : respire au repos, vibre avec la voix, tourne quand il réfléchit.
class _Orb extends CustomPainter {
  _Orb(this.t, this.level, this.st, this.color);
  final double t, level;
  final AiState st;
  final Color color;

  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero), r = s.shortestSide / 2, base = r * .50;
    final tau = 2 * math.pi;
    double k = 1 + .04 * math.sin(tau * t);
    if (st == AiState.listening) k = 1 + .22 * level + .03 * math.sin(tau * t * 3);
    if (st == AiState.thinking) k = 1 + .03 * math.sin(tau * t * 4);
    if (st == AiState.speaking) k = 1 + .06 * math.sin(tau * t * 8) + .03 * math.sin(tau * t * 5);
    c.drawCircle(ctr, r, Paint()..shader = RadialGradient(colors: [color.withOpacity(.34), color.withOpacity(0)]).createShader(Rect.fromCircle(center: ctr, radius: r)));
    for (var i = 0; i < 3; i++) {
      final rr = base * k * (1.20 + i * .20) + base * .04 * math.sin(tau * (t * (1 + i * .35) + i / 3));
      c.drawCircle(ctr, rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = color.withOpacity(.30 - i * .08));
    }
    if (st == AiState.thinking) {
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = color;
      final rect = Rect.fromCircle(center: ctr, radius: base * 1.5);
      c.drawArc(rect, tau * t * 2, math.pi * .7, false, p);
      c.drawArc(rect, tau * t * 2 + math.pi, math.pi * .7, false, p..color = color.withOpacity(.5));
    }
    final core = Rect.fromCircle(center: ctr, radius: base * k);
    c.drawCircle(ctr, base * k, Paint()..shader = RadialGradient(center: const Alignment(-.3, -.4), colors: [Colors.white.withOpacity(.95), color, Color.lerp(color, Colors.black, .55)!], stops: const [0, .42, 1]).createShader(core));
  }

  @override
  bool shouldRepaint(covariant _Orb o) => true;
}

/// Visage réaliste : boucles vidéo (repos, écoute, réflexion, parole) qui se fondent l'une dans l'autre.
/// Fichiers attendus : assets/shadya_ai/face/{idle,listening,thinking,speaking}.mp4
/// Si "idle.mp4" est absent, l'orbe lumineux est affiché à la place (rien ne plante).
class _FaceStage extends StatefulWidget {
  const _FaceStage({required this.state, required this.accent, required this.fallback});
  final AiState state;
  final Color accent;
  final Widget fallback;
  @override
  State<_FaceStage> createState() => _FaceStageState();
}

class _FaceStageState extends State<_FaceStage> {
  static const names = ['idle', 'listening', 'thinking', 'speaking'];
  final Map<String, VideoPlayerController> vc = {};
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    for (final n in names) {
      try {
        final c = VideoPlayerController.asset('assets/shadya_ai/face/$n.mp4', videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true));
        await c.initialize();
        await c.setLooping(true);
        await c.setVolume(0);
        vc[n] = c;
      } catch (_) {}
    }
    loaded = true;
    if (!mounted) return;
    setState(() {});
    sync();
  }

  String get key {
    final k = widget.state == AiState.error ? 'idle' : widget.state.name;
    return vc.containsKey(k) ? k : 'idle';
  }

  void sync() {
    final k = key;
    vc.forEach((n, c) {
      if (n == k) {
        c.play();
      } else {
        c.pause();
      }
    });
  }

  @override
  void didUpdateWidget(covariant _FaceStage old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) sync();
  }

  @override
  void dispose() {
    for (final c in vc.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!loaded) return const SizedBox.shrink();
    if (!vc.containsKey('idle')) return widget.fallback;
    final k = key;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: widget.accent.withOpacity(.55), width: 1.6),
        boxShadow: [BoxShadow(color: widget.accent.withOpacity(.35), blurRadius: 36, spreadRadius: 1)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(33),
        child: Stack(fit: StackFit.expand, children: [
          for (final e in vc.entries)
            AnimatedOpacity(
              opacity: e.key == k ? 1 : 0,
              duration: const Duration(milliseconds: 450),
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: e.value.value.size.width, height: e.value.value.size.height, child: VideoPlayer(e.value)),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.center, end: Alignment.bottomCenter, colors: [Color(0x00060A12), Color(0xCC060A12)]),
            ),
          ),
        ]),
      ),
    );
  }
}
