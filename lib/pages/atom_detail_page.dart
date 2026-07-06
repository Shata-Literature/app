import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/atom.dart';
import '../services/atom_service.dart';
import '../widgets/status_badge.dart';

class AtomDetailPage extends StatefulWidget {
  final int workId; final int atomId;
  const AtomDetailPage({super.key, required this.workId, required this.atomId});
  @override State<AtomDetailPage> createState() => _AtomDetailPageState();
}

class _AtomDetailPageState extends State<AtomDetailPage> {
  NarrativeAtom? _atom;
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final a = await context.read<AtomService>().detail(widget.workId, widget.atomId);
      if (mounted) setState(() { _atom = a; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_atom == null) return Scaffold(appBar: AppBar(title: const Text('原子详情')), body: const Center(child: Text('加载失败')));
    final a = _atom!;
    return Scaffold(
      appBar: AppBar(title: const Text('叙事原子')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(a.summary, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, children: [
          StatusBadge(status: a.status, type: 'atom'),
          Chip(label: Text(a.creatorDetail?['username'] ?? '#${a.authorId}')),
          if (a.isMultiPerspective) const Chip(label: Text('多视角'), backgroundColor: Color(0xFFE8D5FF)),
        ]),
        if (a.detail != null && a.detail!.isNotEmpty) ...[const SizedBox(height: 16), Text(a.detail!)],
        if (a.rejectReason != null && a.rejectReason!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text('驳回原因: ${a.rejectReason}', style: TextStyle(color: Colors.red.shade700)))),
        ],
        const SizedBox(height: 16),
        if (a.references != null && a.references!.isNotEmpty) ...[
          Text('引用审核', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          ...a.references!.map((ref) => ListTile(
            dense: true, leading: StatusBadge(status: ref.status, type: 'reference'),
            title: Text('${ref.roleType}: ${ref.targetType}#${ref.targetId}'),
            subtitle: ref.rejectReason != null ? Text('原因: ${ref.rejectReason}') : null,
          )),
        ],
        const SizedBox(height: 12),
        Row(children: [
          Text('主体角色: ', style: TextStyle(color: Colors.grey.shade600)),
          Text(a.mainMaterialDetail?['name'] ?? '#${a.mainMaterialId}'),
        ]),
      ]),
    );
  }
}
