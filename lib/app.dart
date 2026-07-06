import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/work_service.dart';
import 'services/atom_service.dart';
import 'services/material_service.dart';
import 'providers/auth_provider.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/home_page.dart';
import 'pages/work_detail_page.dart';
import 'pages/atom_submit_page.dart';
import 'pages/atom_detail_page.dart';
import 'pages/my_atoms_page.dart';
import 'pages/my_materials_page.dart';
import 'pages/invitations_page.dart';
import 'pages/notifications_page.dart';
import 'pages/profile_page.dart';

class MaterialAppWidget extends StatelessWidget {
  final ApiClient apiClient = ApiClient();

  MaterialAppWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService(apiClient);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authService)),
        Provider(create: (_) => WorkService(apiClient)),
        Provider(create: (_) => AtomService(apiClient)),
        Provider(create: (_) => MaterialService(apiClient)),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp.router(
            title: '网文素材协作',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorSchemeSeed: const Color(0xFF6C5CE7),
              useMaterial3: true,
              brightness: Brightness.light,
              appBarTheme: const AppBarTheme(centerTitle: true),
            ),
            routerConfig: _buildRouter(auth),
          );
        },
      ),
    );
  }

  GoRouter _buildRouter(AuthProvider auth) {
    return GoRouter(
      initialLocation: '/home',
      redirect: (context, state) {
        final loggedIn = auth.isLoggedIn;
        final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';
        if (!loggedIn && !isAuthRoute) return '/login';
        if (loggedIn && isAuthRoute) return '/home';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
        GoRoute(path: '/home', builder: (_, _) => const HomePage()),
        GoRoute(path: '/works/:workId', builder: (_, state) => WorkDetailPage(workId: int.parse(state.pathParameters['workId']!))),
        GoRoute(path: '/works/:workId/atoms/:atomId', builder: (_, state) => AtomDetailPage(workId: int.parse(state.pathParameters['workId']!), atomId: int.parse(state.pathParameters['atomId']!))),
        GoRoute(path: '/works/:workId/submit', builder: (_, state) => AtomSubmitPage(workId: int.parse(state.pathParameters['workId']!))),
        GoRoute(path: '/my-atoms', builder: (_, _) => const MyAtomsPage()),
        GoRoute(path: '/my-materials', builder: (_, _) => const MyMaterialsPage()),
        GoRoute(path: '/invitations', builder: (_, _) => const InvitationsPage()),
        GoRoute(path: '/notifications', builder: (_, _) => const NotificationsPage()),
        GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
      ],
    );
  }
}
