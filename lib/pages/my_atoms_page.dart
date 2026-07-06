import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/atom.dart';
import '../services/atom_service.dart';
import '../widgets/status_badge.dart';

class MyAtomsPage extends StatefulWidget {
  const MyAtomsPage({super.key});
  @override State<MyAtomsPage> createState() => _MyAtomsPageState();
}

class _MyAtomsPageState extends State<MyAtomsPage> {
  List<NarrativeAtom> _atoms = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final result = await context.read<AtomService>().listMy();
      if (mounted) setState(() { _atoms = result['list'] as List<NarrativeAtom>; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的原子')),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _atoms.isEmpty ? const Center(child: Text('暂无原子'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              itemCount: _atoms.length,
              itemBuilder: (_, i) {
                final a = _atoms[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    title: Text(a.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text('作品 #${a.workId}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      StatusBadge(status: a.status, type: 'atom'),
                      if (a.status == 'rejected' || a.status == 'confirmation_failed')
                        IconButton(icon: const Icon(Icons.refresh, color: Colors.orange), onPressed: () async {
                          await context.read<AtomService>().resubmit(a.id, {'summary': a.summary});
                          _load();
                        }),
                      if (a.status == 'draft' || a.status == 'rejected' || a.status == 'confirmation_failed')
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () async {
                          await context.read<AtomService>().deleteMy(a.id);
                          _load();
                        }),
                    ]),
                    onTap: () => context.push('/works/${a.workId}/atoms/${a.id}'),
                  ),
                );
              },
            ),
          ),
    );
  }
}
