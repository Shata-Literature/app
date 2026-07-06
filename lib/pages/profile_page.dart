import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    return Scaffold(
      appBar: AppBar(title: const Text('个人中心')),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: Theme.of(context).colorScheme.primaryContainer.withAlpha(60),
            child: Row(children: [
              CircleAvatar(radius: 30, backgroundColor: Theme.of(context).colorScheme.primary,
                child: Text(user?.username.isNotEmpty == true ? user!.username[0].toUpperCase() : '?', style: const TextStyle(fontSize: 24, color: Colors.white)),
              ),
              const SizedBox(width: 16),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.username ?? '', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                Text(user?.email ?? '', style: TextStyle(color: Colors.grey.shade600)),
                Chip(label: Text(user?.role == 'admin' ? '管理员' : '用户', style: const TextStyle(fontSize: 12))),
              ]),
            ]),
          ),
          ListTile(leading: const Icon(Icons.article_outlined), title: const Text('我的原子'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/my-atoms')),
          ListTile(leading: const Icon(Icons.category_outlined), title: const Text('我的素材'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/my-materials')),
          ListTile(leading: const Icon(Icons.mail_outline), title: const Text('邀请处理'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/invitations')),
          ListTile(leading: const Icon(Icons.notifications_outlined), title: const Text('通知'), trailing: const Icon(Icons.chevron_right), onTap: () => context.push('/notifications')),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red), title: const Text('退出登录', style: TextStyle(color: Colors.red)),
            onTap: () async { await auth.logout(); if (context.mounted) context.go('/login'); },
          ),
        ],
      ),
    );
  }
}
