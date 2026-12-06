import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'xs_i18n.dart';
import 'xs_store.dart';
import 'xs_voice.dart';

const kXsGreen = Color(0xFF0B5D4B);

/// Scanner de billet : valeur -> 3 gestes (toucher, regarder, incliner) -> photo sous lampe UV -> résultat.
/// Tout est guidé par pictogrammes, boutons ✔ / ✘ et voix : aucune lecture n'est nécessaire.
class XsScanFlow extends StatefulWidget {
  const XsScanFlow({super.key});
  @override
  State<XsScanFlow> createState() => _ScanFlowState();
}

class _ScanFlowState extends State<XsScanFlow> {
  static const dens = [500, 1000, 2000, 5000, 10000];
  static const icons = [Icons.touch_app, Icons.visibility, Icons.screen_rotation_alt];
  static const keys = ['v_touch', 'v_look', 'v_tilt'];
  int den = 0;
  int stage = 0; // 0 valeur, 1-3 gestes, 4 photo UV, 5 résultat
  final List<String> ans = ['', '', ''];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => XsVoice.say(XS.t('v_pick')));
  }

  @override
  void dispose() {
    XsVoice.stop();
    super.dispose();
  }

  String get verdict => ans.contains('n') ? 'bad' : (ans.contains('u') ? 'mid' : 'ok');

  void go(int s) {
    setState(() => stage = s);
    if (s >= 1 && s <= 3) XsVoice.say(XS.t(keys[s - 1]));
    if (s == 4) XsVoice.say(XS.t('v_uv'));
    if (s == 5) {
      final v = verdict;
      XsStore.add('banknote', '$den FCFA', v);
      XsVoice.say(XS.t('v_$v'));
      HapticFeedback.heavyImpact();
      if (v == 'bad') Future.delayed(const Duration(milliseconds: 350), HapticFeedback.heavyImpact);
    }
  }

  void restart() {
    setState(() {
      stage = 0;
      ans.setAll(0, ['', '', '']);
    });
    XsVoice.say(XS.t('v_pick'));
  }

  @override
  Widget build(BuildContext context) {
    if (stage == 5) return result();
    return Scaffold(
      appBar: AppBar(
        title: Text(XS.t('scan')),
        actions: [
          IconButton(
            icon: const Icon(Icons.volume_up),
            onPressed: () => XsVoice.say(XS.t(stage == 0 ? 'v_pick' : stage == 4 ? 'v_uv' : keys[stage - 1])),
          ),
        ],
      ),
      body: SafeArea(
        child: stage == 0
            ? pick()
            : stage <= 3
                ? gesture()
                : _CamPane(onShot: () => go(5), onSkip: () => go(5)),
      ),
    );
  }

  Widget pick() => Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.25,
          children: [
            for (final d in dens)
              Material(
                color: Colors.white,
                elevation: 1,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    den = d;
                    go(1);
                  },
                  child: Center(child: Text('$d', style: const TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: kXsGreen))),
                ),
              ),
          ],
        ),
      );

  Widget gesture() {
    final i = stage - 1;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        LinearProgressIndicator(value: stage / 4, minHeight: 8, borderRadius: BorderRadius.circular(8)),
        const Spacer(),
        Container(
          width: 190,
          height: 190,
          decoration: const BoxDecoration(color: Color(0xFFE3F1EA), shape: BoxShape.circle),
          child: Icon(icons[i], size: 110, color: kXsGreen),
        ),
        const SizedBox(height: 22),
        Text('$stage / 3', style: const TextStyle(fontSize: 16, color: Colors.black54)),
        const SizedBox(height: 6),
        Text(XS.t(keys[i]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
        const Spacer(),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          answer('y', Icons.check_circle, Colors.green.shade700),
          answer('n', Icons.cancel, Colors.red.shade700),
          answer('u', Icons.help, Colors.amber.shade800),
        ]),
        const SizedBox(height: 12),
      ]),
    );
  }

  Widget answer(String v, IconData ic, Color c) => GestureDetector(
        onTap: () {
          ans[stage - 1] = v;
          HapticFeedback.mediumImpact();
          go(stage + 1);
        },
        child: Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(26)),
          child: Icon(ic, color: Colors.white, size: 58),
        ),
      );

  Widget result() {
    final v = verdict;
    final c = {'ok': Colors.green.shade700, 'mid': Colors.amber.shade800, 'bad': Colors.red.shade700}[v]!;
    final ic = {'ok': Icons.check_circle, 'mid': Icons.help, 'bad': Icons.cancel}[v]!;
    return Scaffold(
      backgroundColor: c,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),
            Icon(ic, size: 180, color: Colors.white),
            const SizedBox(height: 16),
            Text('$den FCFA', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(XS.t(v), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(XS.t('${v}p'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const Spacer(),
            Row(children: [
              IconButton(iconSize: 44, color: Colors.white, icon: const Icon(Icons.volume_up), onPressed: () => XsVoice.say(XS.t('v_$v'))),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: c, minimumSize: const Size(0, 64)),
                  onPressed: restart,
                  child: Text(XS.t('again'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(iconSize: 44, color: Colors.white, icon: const Icon(Icons.home), onPressed: () => Navigator.of(context).pop()),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Caméra : cadre de visée + gros bouton de prise de vue (photo sous lampe UV).
class _CamPane extends StatefulWidget {
  const _CamPane({required this.onShot, required this.onSkip});
  final VoidCallback onShot, onSkip;
  @override
  State<_CamPane> createState() => _CamPaneState();
}

class _CamPaneState extends State<_CamPane> {
  CameraController? c;
  bool err = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    try {
      final cams = await availableCameras();
      final ctl = CameraController(cams.first, ResolutionPreset.high, enableAudio: false);
      await ctl.initialize();
      if (!mounted) {
        await ctl.dispose();
        return;
      }
      setState(() => c = ctl);
    } catch (_) {
      if (mounted) setState(() => err = true);
    }
  }

  @override
  void dispose() {
    c?.dispose();
    super.dispose();
  }

  Future<void> shot() async {
    try {
      await c!.takePicture();
      HapticFeedback.mediumImpact();
    } catch (_) {}
    widget.onShot();
  }

  @override
  Widget build(BuildContext context) {
    final ctl = c;
    if (err) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.no_photography, size: 72),
          const SizedBox(height: 8),
          Text(XS.t('camErr')),
          const SizedBox(height: 14),
          FilledButton(onPressed: widget.onSkip, child: Text(XS.t('skip'))),
        ]),
      );
    }
    if (ctl == null) return const Center(child: CircularProgressIndicator());
    final ps = ctl.value.previewSize!;
    return Column(children: [
      Expanded(
        child: Stack(alignment: Alignment.center, children: [
          ClipRect(
            child: SizedBox.expand(
              child: FittedBox(fit: BoxFit.cover, child: SizedBox(width: ps.height, height: ps.width, child: CameraPreview(ctl))),
            ),
          ),
          FractionallySizedBox(
            widthFactor: .88,
            child: AspectRatio(
              aspectRatio: 2,
              child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 3), borderRadius: BorderRadius.circular(16))),
            ),
          ),
          const Positioned(top: 14, child: Icon(Icons.flashlight_on, color: Colors.white, size: 44)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const SizedBox(width: 72),
          GestureDetector(
            onTap: shot,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: kXsGreen, width: 6)),
            ),
          ),
          SizedBox(width: 72, child: TextButton(onPressed: widget.onSkip, child: const Icon(Icons.skip_next, size: 42))),
        ]),
      ),
    ]);
  }
}
