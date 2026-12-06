import 'package:flutter/material.dart';
import 'xs_docs.dart';
import 'xs_i18n.dart';
import 'xs_scan.dart';
import 'xs_voice.dart';

/// POINT D'ENTRÉE : ouvrez ce widget depuis l'application (bouton, menu, carte).
///   Navigator.of(context).push(MaterialPageRoute(builder: (_) => const XScanExHome()));
class XScanExHome extends StatelessWidget {
  const XScanExHome({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
        future: xsInit(),
        builder: (c, s) => s.connectionState != ConnectionState.done
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : const XsShell(child: _XsHomeBody()),
      );
}

class _XsHomeBody extends StatelessWidget {
  const _XsHomeBody();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(XS.t('appName'), style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: .5)),
        actions: [
          ValueListenableBuilder<bool>(
            valueListenable: XsVoice.on,
            builder: (_, v, __) => IconButton(icon: Icon(v ? Icons.volume_up : Icons.volume_off), onPressed: XsVoice.toggle),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: XS.set,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'fr', child: Text('Français')),
              PopupMenuItem(value: 'en', child: Text('English')),
              PopupMenuItem(value: 'ar', child: Text('العربية')),
            ],
          ),
        ],
      ),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 34),
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B5D4B), Color(0xFF14806A)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            child: Column(children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/xscanex/icon.png', width: 64, height: 64,
                    errorBuilder: (_, __, ___) => const Icon(Icons.verified_user, size: 64, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              Text(XS.t('tagline'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
              const SizedBox(height: 26),
              GestureDetector(
                onTap: () => xsOpen(context, const XsScanFlow()),
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 26, spreadRadius: 4)],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.document_scanner, size: 82, color: Color(0xFF0B5D4B)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(XS.t('scan'), textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF0B5D4B), fontWeight: FontWeight.w800, fontSize: 15)),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              _XsBig(Icons.school, 'mDipl', () => xsOpen(context, const XsDocScreen(kind: 'diploma'))),
              const SizedBox(width: 10),
              _XsBig(Icons.badge, 'mId', () => xsOpen(context, const XsDocScreen(kind: 'id'))),
              const SizedBox(width: 10),
              _XsBig(Icons.history, 'mHist', () => xsOpen(context, const XsHistoryScreen())),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(XS.t('disc'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _XsBig extends StatelessWidget {
  const _XsBig(this.icon, this.title, this.onTap);
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Expanded(
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 6),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDFEAE3))),
              child: Column(children: [
                CircleAvatar(radius: 26, backgroundColor: const Color(0xFFE3F1EA), child: Icon(icon, size: 28, color: const Color(0xFF0B5D4B))),
                const SizedBox(height: 8),
                Text(XS.t(title), textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      );
}
