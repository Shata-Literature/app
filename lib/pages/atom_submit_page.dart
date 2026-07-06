import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../services/atom_service.dart';
import '../services/material_service.dart';
import '../models/material.dart';

class AtomSubmitPage extends StatefulWidget {
  final int workId;
  const AtomSubmitPage({super.key, required this.workId});
  @override State<AtomSubmitPage> createState() => _AtomSubmitPageState();
}

class _AtomSubmitPageState extends State<AtomSubmitPage> {
  final _formKey = GlobalKey<FormState>();
  final _summaryCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();
  int? _mainMaterialId;
  int? _initiatorMaterialId;
  int? _timeMaterialId;
  int? _spaceMaterialId;
  List<MaterialItem> _characters = [];
  final List<Map<String, dynamic>> _participants = [];
  bool _submitting = false;

  @override void initState() { super.initState(); _loadCharacters(); }
  @override void dispose() { _summaryCtrl.dispose(); _detailCtrl.dispose(); super.dispose(); }

  Future<void> _loadCharacters() async {
    try {
      final result = await context.read<MaterialService>().list(widget.workId, type: 'character', status: 'approved');
      if (mounted) setState(() => _characters = result['list'] as List<MaterialItem>);
    } catch (_) {}
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mainMaterialId == null) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请选择主体角色'))); return; }
    setState(() => _submitting = true);
    try {
      final data = <String, dynamic>{
        'main_material_id': _mainMaterialId, 'summary': _summaryCtrl.text.trim(),
        'detail': _detailCtrl.text.trim(), 'time_material_id': _timeMaterialId ?? 0,
        'space_material_id': _spaceMaterialId ?? 0,
      };
      if (_initiatorMaterialId != null) data['initiator_material_id'] = _initiatorMaterialId;
      if (_participants.isNotEmpty) data['participants'] = _participants;
      await context.read<AtomService>().submit(widget.workId, data);
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('投稿成功，等待审核'))); context.pop(); }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('投稿失败: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('投稿叙事原子')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          // Main character
          DropdownButtonFormField<int>(
            initialValue: _mainMaterialId,
            decoration: const InputDecoration(labelText: '主体角色 *', border: OutlineInputBorder()),
            items: _characters.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
            onChanged: (v) { setState(() => _mainMaterialId = v); },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _summaryCtrl,
            decoration: const InputDecoration(labelText: '摘要 *', hintText: '简述发生了什么', border: OutlineInputBorder()),
            maxLength: 200, validator: (v) => v == null || v.trim().isEmpty ? '请输入摘要' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _detailCtrl,
            decoration: const InputDecoration(labelText: '详情 (可选)', hintText: '详细描述', border: OutlineInputBorder()),
            maxLines: 4,
          ),
          const SizedBox(height: 16),
          // Initiator (null = same as main)
          DropdownButtonFormField<int>(
            initialValue: _initiatorMaterialId,
            decoration: const InputDecoration(labelText: '发起角色 (可选)', border: OutlineInputBorder()),
            items: [const DropdownMenuItem<int>(value: null, child: Text('同主体角色'))]
              .followedBy(_characters.map((c) => DropdownMenuItem<int>(value: c.id, child: Text(c.name)))).toList(),
            onChanged: (v) => setState(() => _initiatorMaterialId = v),
          ),
          const SizedBox(height: 16),
          // Add participant
          OutlinedButton.icon(
            onPressed: () { setState(() => _participants.add({})); },
            icon: const Icon(Icons.person_add), label: const Text('添加参与者'),
          ),
          ..._participants.asMap().entries.map((entry) {
            final i = entry.key;
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    decoration: const InputDecoration(labelText: '角色', border: OutlineInputBorder(), isDense: true),
                    items: _characters.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => _participants[i]['material_id'] = v,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: '身份描述', border: OutlineInputBorder(), isDense: true),
                    onChanged: (v) => _participants[i]['role_label'] = v,
                  ),
                ),
                IconButton(icon: const Icon(Icons.remove_circle, color: Colors.red), onPressed: () => setState(() => _participants.removeAt(i))),
              ]),
            );
          }),
          const SizedBox(height: 24),
          SizedBox(height: 48,
            child: ElevatedButton(onPressed: _submitting ? null : _submit, child: Text(_submitting ? '提交中...' : '提交投稿')),
          ),
        ]),
      ),
    );
  }
}
