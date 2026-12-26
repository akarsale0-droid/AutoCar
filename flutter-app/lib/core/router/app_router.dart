import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/sell/sell_screen.dart';
import '../../features/favorites/favorites_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/car_details/car_details_screen.dart';
import '../../features/chat/chat_screen.dart';
import '../../features/admin/admin_screen.dart';

// NOTE (temporary, per user request 2026-12-26): the animated splash
// screen is DISABLED and bypassed — the app now opens directly on the
// home screen ('/'). The splash code is kept in the project
// (lib/features/splash/) so it can be re-enabled later by restoring
// `initialLocation: '/splash'` and the SplashScreen import/route.
final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (ctx, err) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/browse', builder: (ctx, err) => const SearchScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/favorites', builder: (ctx, err) => const FavoritesScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (ctx, err) => const ProfileScreen()),
        ]),
      ],
    ),
    GoRoute(path: '/sell', builder: (ctx, err) => const SellScreen()),
    GoRoute(path: '/car/:id', builder: (_, s) => CarDetailsScreen(carId: s.pathParameters['id']!)),
    GoRoute(path: '/chat/:id', builder: (_, s) => ChatScreen(conversationId: s.pathParameters['id'] ?? '')),
    GoRoute(path: '/admin', builder: (ctx, err) => const AdminScreen()),
  ],
);

/// Bottom bar with a centered orange "sell" FAB, per the design spec.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final i = navigationShell.currentIndex;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: navigationShell.goBranch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.search), label: 'تصفح'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضلة'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'حسابي'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/sell'),
        backgroundColor: const Color(0xFFFF6B1A),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
