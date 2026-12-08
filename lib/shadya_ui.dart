import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Nouvelle interface de Shadya AI : vidéo plein écran + carrousel d'icônes en bas.
/// Aucune logique ici : tout vient de main.dart (voix, IA, domotique…).

enum ShadyaMood { repos, ecoute, reflechit, parle }

class ShadyaTile {
  const ShadyaTile(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class ShadyaHomeView extends StatefulWidget {
  const ShadyaHomeView({
    super.key,
    required this.mood,
    required this.listening,
    required this.caption,
    required this.onMic,
    required this.tiles,
    this.answer,
    this.prepLabel,
    this.prepProgress,
  });
  final ShadyaMood mood;
  final bool listening;
  final String caption;
  final String? answer;
  final VoidCallback onMic;
  final List<ShadyaTile> tiles;
  final String? prepLabel; // « Préparation de la voix hors ligne… »
  final double? prepProgress; // 0..1, null = indéterminé

  @override
  State<ShadyaHomeView> createState() => _ShadyaHomeViewState();
}

class _ShadyaHomeViewState extends State<ShadyaHomeView> with SingleTickerProviderStateMixin {
  late final AnimationController anim = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();

  static const _accents = {
    ShadyaMood.repos: Color(0xFFC4E100),
    ShadyaMood.ecoute: Color(0xFF4DA8FF),
    ShadyaMood.reflechit: Color(0xFFB58CFF),
    ShadyaMood.parle: Color(0xFFFFC857),
  };

  @override
  void dispose() {
    anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = _accents[widget.mood]!;
    return Scaffold(
      backgroundColor: const Color(0xFF060A12),
      body: Stack(fit: StackFit.expand, children: [
        // 1) Vidéo plein écran (repli : fond lumineux + orbe)
        ExcludeSemantics(
          child: _Stage(
            mood: widget.mood,
            fallback: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(center: const Alignment(0, -.35), radius: 1.1, colors: [a.withOpacity(.24), const Color(0xFF0B1626), const Color(0xFF060A12)], stops: const [0, .55, 1]),
              ),
              child: Align(
                alignment: const Alignment(0, -.35),
                child: SizedBox(
                  width: 280,
                  height: 280,
                  child: AnimatedBuilder(
                    animation: anim,
                    builder: (_, __) => CustomPaint(painter: _Orb(anim.value, widget.mood, a)),
                  ),
                ),
              ),
            ),
          ),
        ),
        // 2) Voile pour la lisibilité
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x99060A12), Color(0x00060A12), Color(0x00060A12), Color(0xF0060A12)], stops: [0, .20, .46, 1]),
            ),
            child: SizedBox.expand(),
          ),
        ),
        // 3) Interface
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(children: [
                const Text('Shadya AI', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: .6)),
                const SizedBox(width: 8),
                Container(width: 8, height: 8, decoration: BoxDecoration(color: a, shape: BoxShape.circle, boxShadow: [BoxShadow(color: a, blurRadius: 8)])),
                const Spacer(),
                const Text('Assistant virtuel (IA)', style: TextStyle(color: Colors.white60, fontSize: 11)),
              ]),
            ),
            if (widget.prepLabel != null)
              Container(
                margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: Colors.black.withOpacity(.45), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.prepLabel!, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: widget.prepProgress, minHeight: 4, borderRadius: BorderRadius.circular(4), color: a, backgroundColor: Colors.white24),
                ]),
              ),
            const Spacer(),
            if (widget.caption.isNotEmpty)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Padding(
                  key: ValueKey(widget.caption),
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: Text(widget.caption, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w300, height: 1.3, shadows: [Shadow(color: Colors.black54, blurRadius: 12)])),
                ),
              ),
            if (widget.answer != null)
              Container(
                margin: const EdgeInsets.fromLTRB(22, 10, 22, 0),
                padding: const EdgeInsets.all(14),
                constraints: const BoxConstraints(maxHeight: 170),
                decoration: BoxDecoration(color: Colors.black.withOpacity(.42), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white24)),
                child: SingleChildScrollView(child: Text(widget.answer!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4))),
              ),
            const SizedBox(height: 16),
            Semantics(
              button: true,
              label: widget.listening ? 'Arrêter' : 'Parler',
              child: GestureDetector(
                onTap: widget.onMic,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, a.withOpacity(.65)]),
                    boxShadow: [BoxShadow(color: a.withOpacity(.55), blurRadius: 30, spreadRadius: 2)],
                  ),
                  child: Icon(widget.listening ? Icons.stop_rounded : Icons.mic_rounded, size: 38, color: const Color(0xFF06101C)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _Dock(tiles: widget.tiles, accent: a),
            const SizedBox(height: 6),
          ]),
        ),
      ]),
    );
  }
}

/// Visage vidéo plein écran : assets/shadya_ai/face/{idle,listening,thinking,speaking}.mp4
class _Stage extends StatefulWidget {
  const _Stage({required this.mood, required this.fallback});
  final ShadyaMood mood;
  final Widget fallback;
  @override
  State<_Stage> createState() => _StageState();
}

class _StageState extends State<_Stage> {
  static const files = {ShadyaMood.repos: 'idle', ShadyaMood.ecoute: 'listening', ShadyaMood.reflechit: 'thinking', ShadyaMood.parle: 'speaking'};
  final Map<String, VideoPlayerController> vc = {};
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    for (final n in files.values) {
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
    final k = files[widget.mood]!;
    return vc.containsKey(k) ? k : 'idle';
  }

  void sync() {
    final k = key;
    vc.forEach((n, c) => n == k ? c.play() : c.pause());
  }

  @override
  void didUpdateWidget(covariant _Stage old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood) sync();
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
    if (!loaded) return const ColoredBox(color: Color(0xFF060A12));
    if (!vc.containsKey('idle')) return widget.fallback;
    final k = key;
    return Stack(fit: StackFit.expand, children: [
      for (final e in vc.entries)
        AnimatedOpacity(
          opacity: e.key == k ? 1 : 0,
          duration: const Duration(milliseconds: 450),
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(width: e.value.value.size.width, height: e.value.value.size.height, child: VideoPlayer(e.value)),
          ),
        ),
    ]);
  }
}

/// Carrousel d'icônes : défile de gauche à droite ; l'icône du centre grandit et s'illumine.
class _Dock extends StatefulWidget {
  const _Dock({required this.tiles, required this.accent});
  final List<ShadyaTile> tiles;
  final Color accent;
  @override
  State<_Dock> createState() => _DockState();
}

class _DockState extends State<_Dock> {
  final PageController pc = PageController(viewportFraction: .27);

  @override
  void dispose() {
    pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 128,
        child: AnimatedBuilder(
          animation: pc,
          builder: (_, __) {
            final page = pc.hasClients && pc.position.haveDimensions ? (pc.page ?? 0.0) : 0.0;
            return PageView.builder(
              controller: pc,
              clipBehavior: Clip.none,
              itemCount: widget.tiles.length,
              itemBuilder: (_, i) {
                final d = (page - i).abs().clamp(0.0, 2.0).toDouble();
                final dd = d.clamp(0.0, 1.0).toDouble();
                final it = widget.tiles[i];
                return Transform.translate(
                  offset: Offset(0, d * 14),
                  child: Transform.scale(
                    scale: 1 - d * .16,
                    child: Opacity(
                      opacity: (1 - d * .28).clamp(.35, 1.0).toDouble(),
                      child: GestureDetector(
                        onTap: () {
                          pc.animateToPage(i, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                          it.onTap();
                        },
                        child: Semantics(
                          button: true,
                          label: it.label,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Colors.white.withOpacity(.22), Colors.white.withOpacity(.06)]),
                                border: Border.all(color: Color.lerp(widget.accent, Colors.white24, dd)!, width: 1.4),
                                boxShadow: [BoxShadow(color: widget.accent.withOpacity(.38 * (1 - dd)), blurRadius: 22)],
                              ),
                              child: Icon(it.icon, color: Colors.white, size: 30),
                            ),
                            const SizedBox(height: 8),
                            Text(it.label, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white.withOpacity(.92), fontSize: 12, fontWeight: FontWeight.w500, shadows: const [Shadow(color: Colors.black54, blurRadius: 8)])),
                          ]),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
}

/// Orbe lumineux affiché tant que la vidéo du visage n'est pas ajoutée.
class _Orb extends CustomPainter {
  _Orb(this.t, this.mood, this.color);
  final double t;
  final ShadyaMood mood;
  final Color color;

  @override
  void paint(Canvas c, Size s) {
    final ctr = s.center(Offset.zero), r = s.shortestSide / 2, base = r * .50, tau = 2 * math.pi;
    double k = 1 + .04 * math.sin(tau * t);
    if (mood == ShadyaMood.ecoute) k = 1 + .10 * math.sin(tau * t * 3).abs() + .05;
    if (mood == ShadyaMood.reflechit) k = 1 + .03 * math.sin(tau * t * 4);
    if (mood == ShadyaMood.parle) k = 1 + .06 * math.sin(tau * t * 8) + .03 * math.sin(tau * t * 5);
    c.drawCircle(ctr, r, Paint()..shader = RadialGradient(colors: [color.withOpacity(.34), color.withOpacity(0)]).createShader(Rect.fromCircle(center: ctr, radius: r)));
    for (var i = 0; i < 3; i++) {
      final rr = base * k * (1.20 + i * .20) + base * .04 * math.sin(tau * (t * (1 + i * .35) + i / 3));
      c.drawCircle(ctr, rr, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = color.withOpacity(.30 - i * .08));
    }
    if (mood == ShadyaMood.reflechit) {
      final p = Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = color;
      c.drawArc(Rect.fromCircle(center: ctr, radius: base * 1.5), tau * t * 2, math.pi * .7, false, p);
    }
    final core = Rect.fromCircle(center: ctr, radius: base * k);
    c.drawCircle(ctr, base * k, Paint()..shader = RadialGradient(center: const Alignment(-.3, -.4), colors: [Colors.white.withOpacity(.95), color, Color.lerp(color, Colors.black, .55)!], stops: const [0, .42, 1]).createShader(core));
  }

  @override
  bool shouldRepaint(covariant _Orb o) => true;
}
