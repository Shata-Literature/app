import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/material.dart';
import '../services/material_service.dart';
import '../services/work_service.dart';
import '../widgets/status_badge.dart';

class MyMaterialsPage extends StatefulWidget {
  const MyMaterialsPage({super.key});
  @override State<MyMaterialsPage> createState() => _MyMaterialsPageState();
}

class _MyMaterialsPageState extends State<MyMaterialsPage> {
  List<MaterialItem> _materials = [];
  bool _loading = true;

  @override void initState() { super.initState(); _loadMaterials(); }

  Future<void> _loadMaterials() async {
    setState(() => _loading = true);
    try {
      final works = await context.read<WorkService>().listMyMemberWorks();
      if (works.isEmpty) { if (mounted) setState(() => _loading = false); return; }
      final result = await context.read<MaterialService>().list(works.first.id);
      if (mounted) setState(() { _materials = result['list'] as List<MaterialItem>; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的素材')),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _materials.isEmpty ? const Center(child: Text('暂无素材'))
        : RefreshIndicator(
            onRefresh: _loadMaterials,
            child: ListView.builder(
              itemCount: _materials.length,
              itemBuilder: (_, i) {
                final m = _materials[i];
                final typeIcon = {'character': Icons.person, 'scene': Icons.landscape, 'order': Icons.gavel, 'civilization': Icons.account_balance, 'time_node': Icons.access_time, 'space_node': Icons.place}[m.type] ?? Icons.category;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Icon(typeIcon),
                    title: Text(m.name),
                    subtitle: Text(m.status == 'approved' && m.isPublished ? '已发布' : m.status == 'approved' ? '未发布' : ''),
                    trailing: StatusBadge(status: m.status, type: 'material'),
                  ),
                );
              },
            ),
          ),
    );
  }
}
