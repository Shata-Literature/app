import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/atom_service.dart';

class InvitationsPage extends StatefulWidget {
  const InvitationsPage({super.key});
  @override State<InvitationsPage> createState() => _InvitationsPageState();
}

class _InvitationsPageState extends State<InvitationsPage> {
  List _invitations = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await context.read<AtomService>().listInvitations();
      if (mounted) setState(() { _invitations = list; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('邀请处理')),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _invitations.isEmpty ? const Center(child: Text('暂无待处理的邀请'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              itemCount: _invitations.length,
              itemBuilder: (_, i) {
                final inv = _invitations[i];
                // inv could be atom_reference or link request
                final isRef = inv['target_type'] != null;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(isRef ? '引用审核: ${inv['role_type']}' : '关联请求',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('原子 #${inv['atom_id']}', style: TextStyle(color: Colors.grey.shade600)),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                        TextButton(onPressed: () async {
                          await context.read<AtomService>().rejectInvitation(inv['id']);
                          _load();
                        }, child: const Text('拒绝')),
                        const SizedBox(width: 8),
                        ElevatedButton(onPressed: () async {
                          await context.read<AtomService>().acceptInvitation(inv['id']);
                          _load();
                        }, child: const Text('接受')),
                      ]),
                    ]),
                  ),
                );
              },
            ),
          ),
    );
  }
}
