import 'dart:math' as math;
import 'package:flutter/material.dart';

/// États du visage de Shadya.
enum ShadyaAvatarState { repos, ecoute, reflechit, parle }

/// Visage animé de Shadya, dessiné en pur Flutter :
/// aucun fichier image, aucune donnée internet, fonctionne hors ligne.
class ShadyaAvatar extends StatefulWidget {
  final ShadyaAvatarState etat;
  final double taille;

  const ShadyaAvatar({
    super.key,
    required this.etat,
    this.taille = 200,
  });

  @override
  State<ShadyaAvatar> createState() => _ShadyaAvatarState();
}

class _ShadyaAvatarState extends State<ShadyaAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.taille,
      height: widget.taille,
      child: AnimatedBuilder(
        animation: _ctrl,
        builder: (context, _) {
          final secondes = _ctrl.value * 60.0;
          return CustomPaint(
            painter: _ShadyaPainter(widget.etat, secondes),
          );
        },
      ),
    );
  }
}

class _ShadyaPainter extends CustomPainter {
  final ShadyaAvatarState etat;
  final double t; // temps en secondes

  _ShadyaPainter(this.etat, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Léger mouvement de respiration
    final respiration = math.sin(t * 2.0) * h * 0.008;
    canvas.save();
    canvas.translate(0, respiration);

    final centre = Offset(w / 2, h * 0.5);
    final rayon = w * 0.42;

    // Halo coloré selon l'état
    final Color halo;
    switch (etat) {
      case ShadyaAvatarState.ecoute:
        halo = const Color(0xFF4CAF50);
        break;
      case ShadyaAvatarState.reflechit:
        halo = const Color(0xFFFFB300);
        break;
      case ShadyaAvatarState.parle:
        halo = const Color(0xFF1E88E5);
        break;
      case ShadyaAvatarState.repos:
        halo = const Color(0xFFBDBDBD);
        break;
    }
    final pulsation = etat == ShadyaAvatarState.repos
        ? 0.0
        : (math.sin(t * 4.0) + 1) / 2;
    canvas.drawCircle(
      centre,
      rayon + w * 0.04 + pulsation * w * 0.02,
      Paint()..color = halo.withOpacity(0.25 + pulsation * 0.15),
    );

    // Cheveux (arrière)
    canvas.drawOval(
      Rect.fromCenter(
          center: centre.translate(0, -rayon * 0.05),
          width: rayon * 2.25,
          height: rayon * 2.3),
      Paint()..color = const Color(0xFF2B1B14),
    );

    // Visage
    final peau = Paint()..color = const Color(0xFF8D5A3C);
    canvas.drawOval(
      Rect.fromCenter(
          center: centre.translate(0, rayon * 0.05),
          width: rayon * 1.8,
          height: rayon * 2.05),
      peau,
    );

    // Frange
    final frange = Path()
      ..moveTo(centre.dx - rayon * 0.9, centre.dy - rayon * 0.3)
      ..quadraticBezierTo(centre.dx, centre.dy - rayon * 1.35,
          centre.dx + rayon * 0.9, centre.dy - rayon * 0.3)
      ..quadraticBezierTo(centre.dx, centre.dy - rayon * 0.75,
          centre.dx - rayon * 0.9, centre.dy - rayon * 0.3)
      ..close();
    canvas.drawPath(frange, Paint()..color = const Color(0xFF2B1B14));

    // Yeux
    final yeuxY = centre.dy - rayon * 0.12;
    final ecartYeux = rayon * 0.42;
    _dessinerYeux(canvas, centre.dx, yeuxY, ecartYeux, rayon);

    // Sourcils
    final sourcil = Paint()
      ..color = const Color(0xFF2B1B14)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = rayon * 0.06;
    final levee = etat == ShadyaAvatarState.reflechit ? rayon * 0.1 : 0.0;
    for (final cote in [-1.0, 1.0]) {
      final x = centre.dx + cote * ecartYeux;
      final y = yeuxY - rayon * 0.3 - levee;
      final inclinaison =
          etat == ShadyaAvatarState.reflechit ? cote * rayon * 0.06 : 0.0;
      canvas.drawLine(Offset(x - rayon * 0.16, y + inclinaison),
          Offset(x + rayon * 0.16, y - inclinaison), sourcil);
    }

    // Nez
    canvas.drawLine(
      Offset(centre.dx, yeuxY + rayon * 0.12),
      Offset(centre.dx, yeuxY + rayon * 0.4),
      Paint()
        ..color = const Color(0xFF6B4129)
        ..strokeWidth = rayon * 0.05
        ..strokeCap = StrokeCap.round,
    );

    // Bouche
    _dessinerBouche(canvas, centre.dx, centre.dy + rayon * 0.62, rayon);

    // Bulles de réflexion
    if (etat == ShadyaAvatarState.reflechit) {
      final n = ((t * 2.5).floor() % 3) + 1;
      for (var i = 0; i < 3; i++) {
        canvas.drawCircle(
          Offset(centre.dx + rayon * (0.95 + i * 0.22),
              centre.dy - rayon * (0.7 + i * 0.25)),
          rayon * (0.05 + i * 0.03),
          Paint()
            ..color = i < n
                ? const Color(0xFFFFB300)
                : const Color(0xFFFFB300).withOpacity(0.2),
        );
      }
    }

    // Ondes d'écoute
    if (etat == ShadyaAvatarState.ecoute) {
      for (var i = 0; i < 3; i++) {
        final p = ((t * 1.2) + i / 3) % 1.0;
        final r = rayon * (1.05 + p * 0.35);
        canvas.drawCircle(
          centre,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = const Color(0xFF4CAF50).withOpacity((1 - p) * 0.5),
        );
      }
    }

    canvas.restore();
  }

  void _dessinerYeux(
      Canvas canvas, double cx, double y, double ecart, double rayon) {
    // Clignement toutes les ~3,5 s
    final cycle = t % 3.5;
    final clignement = cycle > 3.35 ? (1 - ((cycle - 3.35) / 0.15 - 1).abs()) : 0.0;
    final ouverture = (1 - clignement).clamp(0.05, 1.0);

    // Regard : vers le haut si réfléchit, léger balayage sinon
    double dx = 0;
    double dy = 0;
    if (etat == ShadyaAvatarState.reflechit) {
      dx = math.sin(t * 1.5) * rayon * 0.05;
      dy = -rayon * 0.06;
    }

    for (final cote in [-1.0, 1.0]) {
      final centreOeil = Offset(cx + cote * ecart, y);
      final largeur = rayon * 0.3;
      final hauteur = rayon * 0.24 * ouverture;

      canvas.drawOval(
        Rect.fromCenter(center: centreOeil, width: largeur, height: hauteur),
        Paint()..color = Colors.white,
      );
      if (ouverture > 0.3) {
        canvas.drawCircle(
          centreOeil.translate(dx, dy),
          rayon * 0.065,
          Paint()..color = const Color(0xFF1B1B1B),
        );
      }
    }
  }

  void _dessinerBouche(Canvas canvas, double cx, double y, double rayon) {
    final largeur = rayon * 0.5;
    final levres = Paint()..color = const Color(0xFF8E2A2A);

    switch (etat) {
      case ShadyaAvatarState.parle:
        // Mouvement de parole : mélange de deux sinusoïdes pour un rythme naturel
        final ouverture =
            ((math.sin(t * 14) + math.sin(t * 9.3) * 0.6) + 1.6) / 3.2;
        final hauteur = rayon * (0.04 + ouverture * 0.26);
        final rect = Rect.fromCenter(
            center: Offset(cx, y), width: largeur * 0.9, height: hauteur);
        canvas.drawOval(rect, levres);
        canvas.drawOval(
          Rect.fromCenter(
              center: Offset(cx, y + hauteur * 0.15),
              width: largeur * 0.55,
              height: hauteur * 0.5),
          Paint()..color = const Color(0xFF4A0F0F),
        );
        break;
      case ShadyaAvatarState.reflechit:
        canvas.drawLine(
          Offset(cx - largeur * 0.3, y),
          Offset(cx + largeur * 0.3, y),
          Paint()
            ..color = const Color(0xFF8E2A2A)
            ..strokeWidth = rayon * 0.06
            ..strokeCap = StrokeCap.round,
        );
        break;
      case ShadyaAvatarState.ecoute:
      case ShadyaAvatarState.repos:
        final sourire = Path()
          ..moveTo(cx - largeur / 2, y - rayon * 0.02)
          ..quadraticBezierTo(
              cx, y + rayon * 0.2, cx + largeur / 2, y - rayon * 0.02);
        canvas.drawPath(
          sourire,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = const Color(0xFF8E2A2A)
            ..strokeWidth = rayon * 0.07
            ..strokeCap = StrokeCap.round,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ShadyaPainter old) => true;
}
