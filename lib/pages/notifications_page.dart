import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List _notifications = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final client = context.read<ApiClient>();
      final res = await client.dio.get('/notifications', queryParameters: {'page_size': 50});
      if (mounted) setState(() { _notifications = res.data['data']['list'] ?? []; _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _markRead(int id) async {
    final client = context.read<ApiClient>();
    await client.dio.put('/notifications/$id/read');
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('通知')),
      body: _loading ? const Center(child: CircularProgressIndicator())
        : _notifications.isEmpty ? const Center(child: Text('暂无通知'))
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.builder(
              itemCount: _notifications.length,
              itemBuilder: (_, i) {
                final n = _notifications[i];
                return ListTile(
                  leading: Icon(n['is_read'] == true ? Icons.notifications_none : Icons.notifications_active, color: n['is_read'] == true ? Colors.grey : Colors.orange),
                  title: Text(n['title'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text(n['created_at'] ?? '', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                  onTap: () => _markRead(n['id']),
                );
              },
            ),
          ),
    );
  }
}
