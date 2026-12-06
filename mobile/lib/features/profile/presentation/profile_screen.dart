import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/widgets/editorial_widgets.dart';
import '../../auth/data/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Preferences')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: user != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: p.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                user.fullName.isNotEmpty
                                    ? user.fullName[0].toUpperCase()
                                    : 'T',
                                style: const TextStyle(
                                  color: Color(0xFFF6F4EE),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.fullName, style: textTheme.headlineMedium),
                                  Text(user.email, style: textTheme.bodyMedium),
                                  if (user.phone.isNotEmpty)
                                    Text(user.phone, style: textTheme.bodySmall),
                                ],
                              ),
                            ),
                            const StatusChip(label: 'TRAVELER', statusType: 'open'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        EditorialOutlineButton(
                          label: 'Sign Out',
                          icon: Icons.logout,
                          onPressed: () async {
                            await ref.read(authProvider.notifier).signOut();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Signed out. Browsing as Guest.')),
                              );
                            }
                          },
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionKicker(
                          label: 'Guest Traveler',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 10),
                        Text('Sign in to sync your bookings', style: textTheme.headlineMedium),
                        const SizedBox(height: 6),
                        Text(
                          'You can freely browse all destinations, tours, mountain stays, 4x4 rentals, and live NHMP road statuses as a guest.',
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        PrimaryButton(
                          label: 'Sign In / Create Account',
                          icon: Icons.login,
                          onPressed: () => context.push('/auth'),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
                  secondary: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                    color: p.primary,
                  ),
                  title: const Text('Editorial Night Mode'),
                  subtitle: Text(
                    themeMode == ThemeMode.dark
                        ? 'Warm Charcoal (#141311) & Raw Bone'
                        : 'Warm Bone Linen (#F6F4EE) & Deep Ink',
                  ),
                ),
                Divider(height: 1, color: p.borderSubtle),
                ListTile(
                  leading: Icon(Icons.receipt_long_outlined, color: p.primary),
                  title: const Text('My Bookings'),
                  subtitle: const Text('View confirmed itineraries & reservation IDs'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/bookings'),
                ),
                Divider(height: 1, color: p.borderSubtle),
                ListTile(
                  leading: Icon(Icons.map_outlined, color: p.primary),
                  title: const Text('Interactive Pakistan Map'),
                  subtitle: const Text('Destinations, mountain resorts & road alerts'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/map'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('24/7 Domestic Travel Desk', style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Helpline: ${AppConstants.supportPhone}', style: textTheme.bodyMedium),
                  Text('Email: ${AppConstants.supportEmail}', style: textTheme.bodyMedium),
                  Text('Office: ${AppConstants.headOffice}', style: textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
