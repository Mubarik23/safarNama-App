import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/data/auth_provider.dart';
import '../../shared/widgets/editorial_widgets.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import '../theme/theme_provider.dart';

class SafarAppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const SafarAppShell({
    super.key,
    required this.navigationShell,
  });

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final themeMode = ref.watch(themeModeProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: InkWell(
          onTap: () => _onDestinationSelected(0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SafarLogo(size: 32),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  AppConstants.appName,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).appBarTheme.titleTextStyle,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: p.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const Text(
                  AppConstants.appBadge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFFF6F4EE),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Interactive Map',
            onPressed: () => context.push('/map'),
            icon: const Icon(Icons.map_outlined, size: 21),
          ),
          IconButton(
            tooltip: 'Toggle Light/Dark Mode',
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
              size: 21,
            ),
          ),
          IconButton(
            tooltip: authState.isAuthenticated ? 'Profile' : 'Sign In',
            onPressed: () => context.push('/profile'),
            icon: Icon(
              authState.isAuthenticated ? Icons.account_circle : Icons.person_outline,
              size: 22,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      drawer: _SafarDrawer(navigationShell: navigationShell),
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.borderSubtle, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: _onDestinationSelected,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.landscape_outlined),
              selectedIcon: Icon(Icons.landscape),
              label: 'Tours',
            ),
            NavigationDestination(
              icon: Icon(Icons.cabin_outlined),
              selectedIcon: Icon(Icons.cabin),
              label: 'Stays',
            ),
            NavigationDestination(
              icon: Icon(Icons.directions_car_outlined),
              selectedIcon: Icon(Icons.directions_car),
              label: '4x4 Fleet',
            ),
            NavigationDestination(
              icon: Icon(Icons.alt_route_outlined),
              selectedIcon: Icon(Icons.alt_route),
              label: 'Roads',
            ),
          ],
        ),
      ),
    );
  }
}

class _SafarDrawer extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const _SafarDrawer({required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final user = authState.user;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: BoxDecoration(
                color: p.bgElevated,
                border: Border(bottom: BorderSide(color: p.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const SafarLogo(size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SafarNama PK',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(
                              AppConstants.appTagline,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user != null ? user.fullName : 'Browsing as Guest',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                  ),
                  Text(
                    user != null ? user.email : 'Sign in anytime to cloud-sync bookings',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  ListTile(
                    leading: Icon(Icons.map_outlined, color: p.primary),
                    title: const Text('Interactive Pakistan Map'),
                    subtitle: const Text('Valleys, resorts & highway status'),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/map');
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.receipt_long_outlined, color: p.primary),
                    title: const Text('My Bookings'),
                    subtitle: const Text('Reservation receipts & status'),
                    onTap: () {
                      Navigator.pop(context);
                      context.push('/bookings');
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.auto_awesome_outlined, color: p.gold),
                    title: const Text('SafarAI Trip Planner'),
                    subtitle: const Text('Edge Function AI Itinerary (v1.1 Preview)'),
                    onTap: () {
                      Navigator.pop(context);
                      _showAiPlannerPreview(context);
                    },
                  ),
                  Divider(color: p.borderSubtle),
                  SwitchListTile(
                    value: themeMode == ThemeMode.dark,
                    onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                    secondary: Icon(
                      themeMode == ThemeMode.dark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      color: p.primary,
                    ),
                    title: const Text('Dark Mode'),
                  ),
                  ListTile(
                    leading: Icon(Icons.person_outline, color: p.primary),
                    title: Text(user != null ? 'Profile & Settings' : 'Sign In / Register'),
                    onTap: () {
                      Navigator.pop(context);
                      context.push(user != null ? '/profile' : '/auth');
                    },
                  ),
                  if (user != null)
                    ListTile(
                      leading: Icon(Icons.logout, color: p.ruby),
                      title: const Text('Sign Out'),
                      onTap: () async {
                        Navigator.pop(context);
                        await ref.read(authProvider.notifier).signOut();
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'SECP Registered · PTDC Certified\n${AppConstants.supportPhone}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAiPlannerPreview(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionKicker(label: 'Planned for v1.1', icon: Icons.auto_awesome),
            const SizedBox(height: 10),
            Text(
              'SafarAI Edge Itinerary Generator',
              style: Theme.of(ctx).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'In version 1.1, SafarAI connects to a rate-limited Supabase Edge Function to generate custom day-by-day PKR itineraries without exposing LLM API keys in the client binary.',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Browse Guided Tours Now',
              fullWidth: true,
              onPressed: () {
                Navigator.pop(ctx);
                navigationShell.goBranch(1);
              },
            ),
          ],
        ),
      ),
    );
  }
}
