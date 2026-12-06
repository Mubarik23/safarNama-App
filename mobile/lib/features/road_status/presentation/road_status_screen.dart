import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase_client.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class RoadStatusScreen extends ConsumerStatefulWidget {
  const RoadStatusScreen({super.key});

  @override
  ConsumerState<RoadStatusScreen> createState() => _RoadStatusScreenState();
}

class _RoadStatusScreenState extends ConsumerState<RoadStatusScreen> {
  String _statusFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final roadsAsync = ref.watch(roadAlertsProvider);

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          decoration: BoxDecoration(
            color: p.bgPage,
            border: Border(bottom: BorderSide(color: p.borderSubtle)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text('Highway & Pass Clearance', style: textTheme.headlineLarge),
                  ),
                  SectionKicker(
                    label: SupabaseService.isConfigured ? 'Realtime' : 'Advisory',
                    icon: Icons.sensors,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Pull down to refresh KKH, Babusar, Skardu S-1, Deosai & Makran corridors.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  for (final f in const [
                    ('all', 'All Corridors'),
                    ('open', 'Open'),
                    ('restricted', 'Restricted'),
                    ('closed', 'Closed'),
                  ])
                    ChoiceChip(
                      label: Text(f.$2),
                      selected: _statusFilter == f.$1,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _statusFilter = f.$1),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: roadsAsync.when(
            loading: () => const LoadingSkeletonList(count: 4, cardHeight: 130),
            error: (e, _) => EmptyStateView(
              icon: Icons.warning_amber_outlined,
              title: 'Unable to load road advisories',
              subtitle: e.toString(),
              actionLabel: 'Refresh',
              onAction: () => ref.invalidate(roadAlertsProvider),
            ),
            data: (alerts) {
              final filtered = _statusFilter == 'all'
                  ? alerts
                  : alerts.where((a) => a.status == _statusFilter).toList();

              if (filtered.isEmpty) {
                return EmptyStateView(
                  icon: Icons.alt_route,
                  title: 'No corridors in this state',
                  subtitle: 'Switch back to All Corridors to see every highway.',
                  actionLabel: 'Show All Corridors',
                  onAction: () => setState(() => _statusFilter = 'all'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(roadAlertsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, idx) {
                    final road = filtered[idx];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(road.roadName, style: textTheme.titleLarge),
                                ),
                                const SizedBox(width: 8),
                                StatusChip(
                                  label: road.statusLabel,
                                  statusType: road.status,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(road.section, style: textTheme.bodySmall),
                            const SizedBox(height: 10),
                            Text(road.note, style: textTheme.bodyMedium),
                            const SizedBox(height: 10),
                            Divider(color: p.borderSubtle),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 14,
                              runSpacing: 6,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.thermostat_outlined,
                                        size: 15, color: p.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${road.weather} · ${road.temperature}',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.directions_car_outlined,
                                        size: 15, color: p.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      road.suitableVehicles,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
