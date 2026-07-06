import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/work.dart';
import '../services/work_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchCtrl = TextEditingController();
  List<Work> _works = [];
  bool _loading = true;
  int _page = 1;
  bool _hasMore = true;
  String? _category;
  String _sort = 'hot';

  @override void initState() { super.initState(); _load(); }

  Future<void> _load({bool refresh = false}) async {
    if (refresh) { _page = 1; _hasMore = true; }
    if (!_hasMore && !refresh) return;
    setState(() => _loading = true);
    try {
      final service = context.read<WorkService>();
      final result = await service.list(page: _page, keyword: _searchCtrl.text, category: _category, sort: _sort);
      final list = result['list'] as List<Work>;
      final pagination = result['pagination'] as Map<String, dynamic>;
      if (refresh) { _works = list; } else { _works.addAll(list); }
      _hasMore = pagination['has_more'] ?? false;
    } catch (_) {} finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('作品广场'), actions: [
        IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () => context.push('/notifications')),
        IconButton(icon: const Icon(Icons.person_outline), onPressed: () => context.push('/profile')),
      ]),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(hintText: '搜索作品...', prefixIcon: const Icon(Icons.search), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
                  onSubmitted: (_) => _load(refresh: true),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                onSelected: (v) { _sort = v; _load(refresh: true); },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'hot', child: Text('最热')),
                  const PopupMenuItem(value: 'newest', child: Text('最新')),
                ],
                child: Chip(label: Text(_sort == 'hot' ? '最热' : '最新'), avatar: const Icon(Icons.sort, size: 18)),
              ),
            ]),
          ),
          Row(
            children: ['全部', '玄幻', '都市', '科幻', '仙侠', '历史', '悬疑'].map((c) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(c), selected: _category == (c == '全部' ? null : c),
                onSelected: (_) { _category = c == '全部' ? null : c; _load(refresh: true); },
              ),
            )).toList(),
          ),
          Expanded(
            child: _loading && _works.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _works.isEmpty
                ? const Center(child: Text('暂无作品'))
                : NotificationListener<ScrollNotification>(
                    onNotification: (n) { if (n is ScrollEndNotification && n.metrics.pixels >= n.metrics.maxScrollExtent - 50) { _page++; _load(); } return false; },
                    child: ListView.builder(
                      itemCount: _works.length + (_hasMore ? 1 : 0),
                      itemBuilder: (ctx, i) {
                        if (i >= _works.length) return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                        final w = _works[i];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            title: Text(w.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${w.category ?? "未分类"} · ${w.atomCount} 原子 · ${w.memberCount} 成员'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/works/${w.id}'),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
