import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/work.dart';
import '../models/atom.dart';
import '../services/work_service.dart';
import '../services/atom_service.dart';
import '../widgets/status_badge.dart';

class WorkDetailPage extends StatefulWidget {
  final int workId;
  const WorkDetailPage({super.key, required this.workId});
  @override State<WorkDetailPage> createState() => _WorkDetailPageState();
}

class _WorkDetailPageState extends State<WorkDetailPage> {
  Work? _work;
  List<NarrativeAtom> _atoms = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final workService = context.read<WorkService>();
      final atomService = context.read<AtomService>();
      final results = await Future.wait([workService.detail(widget.workId), atomService.list(widget.workId)]);
      final atomsResult = results[1] as Map<String, dynamic>;
      if (mounted) setState(() { _work = results[0] as Work; _atoms = (atomsResult['list'] as List).cast<NarrativeAtom>(); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_work == null) return Scaffold(appBar: AppBar(title: const Text('作品详情')), body: const Center(child: Text('加载失败')));
    final w = _work!;
    return Scaffold(
      appBar: AppBar(title: Text(w.title)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (w.coverUrl != null) ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(w.coverUrl!, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox())),
        const SizedBox(height: 16),
        Text(w.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [
          StatusBadge(status: w.status, type: 'work'),
          Chip(label: Text(w.category ?? '未分类')),
          Chip(label: Text('${w.atomCount} 原子')),
          Chip(label: Text('${w.memberCount} 成员')),
        ]),
        if (w.background != null) ...[const SizedBox(height: 12), Text(w.background!)],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: ElevatedButton.icon(onPressed: () => context.push('/works/${w.id}/submit'), icon: const Icon(Icons.add), label: const Text('投稿原子'))),
          const SizedBox(width: 12),
          OutlinedButton(onPressed: () => context.read<WorkService>().apply(w.id).then((_) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('申请已发送')))), child: const Text('申请加入')),
        ]),
        const SizedBox(height: 20),
        Text('叙事原子', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ..._atoms.map((a) => Card(
          child: ListTile(
            title: Text(a.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text(a.creatorDetail?['username'] ?? '#${a.authorId}'),
            trailing: StatusBadge(status: a.status, type: 'atom'),
            onTap: () => context.push('/works/${w.id}/atoms/${a.id}'),
          ),
        )),
        if (_atoms.isEmpty) const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('暂无原子')))
      ]),
    );
  }
}
