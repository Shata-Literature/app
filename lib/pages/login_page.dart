import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _accountCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override void dispose() { _accountCtrl.dispose(); _passwordCtrl.dispose(); super.dispose(); }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.login(_accountCtrl.text.trim(), _passwordCtrl.text);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.auto_stories, size: 64, color: Color(0xFF6C5CE7)),
                  const SizedBox(height: 12),
                  Text('网文素材协作', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _accountCtrl,
                    decoration: const InputDecoration(labelText: '用户名 / 邮箱', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty ? '请输入用户名或邮箱' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: '密码', prefixIcon: const Icon(Icons.lock), border: const OutlineInputBorder(),
                      suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => _obscure = !_obscure)),
                    ),
                    validator: (v) => v == null || v.length < 6 ? '密码至少6位' : null,
                    onFieldSubmitted: (_) => _login(),
                  ),
                  if (auth.error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(auth.error!, style: const TextStyle(color: Colors.red))),
                  const SizedBox(height: 20),
                  SizedBox(width: double.infinity, height: 48,
                    child: ElevatedButton(onPressed: auth.loading ? null : _login, child: Text(auth.loading ? '登录中...' : '登 录')),
                  ),
                  const SizedBox(height: 12),
                  TextButton(onPressed: () => context.go('/register'), child: const Text('没有账号？立即注册')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
