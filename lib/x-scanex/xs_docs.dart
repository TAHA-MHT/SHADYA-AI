import 'package:flutter/material.dart';
import 'xs_i18n.dart';
import 'xs_store.dart';

/// Diplômes et pièces d'identité : la vérification se fera auprès de l'émetteur (partenaire).
class XsDocScreen extends StatefulWidget {
  const XsDocScreen({super.key, required this.kind});
  final String kind; // 'diploma' ou 'id'
  @override
  State<XsDocScreen> createState() => _DocScreenState();
}

class _DocScreenState extends State<XsDocScreen> {
  final ctrl = TextEditingController();
  bool asked = false;

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final diploma = widget.kind == 'diploma';
    return Scaffold(
      appBar: AppBar(title: Text(XS.t(diploma ? 'mDipl' : 'mId'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(XS.t(diploma ? 'mDiplD' : 'mIdD'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 14),
        if (diploma) ...[
          TextField(controller: ctrl, decoration: InputDecoration(labelText: XS.t('numLbl'), border: const OutlineInputBorder())),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => setState(() => asked = true), child: Text(XS.t('verify'))),
          if (asked) Padding(padding: const EdgeInsets.only(top: 14), child: Text(XS.t('notConn'))),
        ] else
          Chip(label: Text(XS.t('soon'))),
      ]),
    );
  }
}

class XsHistoryScreen extends StatefulWidget {
  const XsHistoryScreen({super.key});
  @override
  State<XsHistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<XsHistoryScreen> {
  late Future<List<Map<String, dynamic>>> f = XsStore.all();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(XS.t('mHist')), actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: XS.t('clear'),
            onPressed: () async {
              await XsStore.clear();
              setState(() => f = XsStore.all());
            },
          ),
        ]),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: f,
          builder: (c, s) {
            final l = s.data ?? [];
            if (l.isEmpty) return Center(child: Text(XS.t('noHist')));
            return ListView.separated(
              itemCount: l.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final m = l[i];
                final col = {'ok': Colors.green.shade800, 'mid': Colors.amber.shade900, 'bad': Colors.red.shade800}[m['result']] ?? Colors.grey;
                return ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(m['title'] as String),
                  subtitle: Text((m['at'] as String).substring(0, 16).replaceFirst('T', ' ')),
                  trailing: Text(XS.t(m['result'] as String), style: TextStyle(color: col, fontWeight: FontWeight.w700)),
                );
              },
            );
          },
        ),
      );
}
