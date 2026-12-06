import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/catalog_cards.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class TransportScreen extends ConsumerStatefulWidget {
  const TransportScreen({super.key});

  @override
  ConsumerState<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends ConsumerState<TransportScreen> {
  String _selectedType = 'All';

  static const List<String> _fleetTypes = [
    'All',
    'SUV',
    'Jeep',
    'Van',
    'Coaster',
    'Sedan',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final vehiclesAsync = ref.watch(vehiclesProvider);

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
              Text('4x4 Jeeps & Chauffeured Fleet', style: textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text(
                'Licensed mountain drivers for KKH, Deosai, Fairy Meadows & Makran.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _fleetTypes.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final type = _fleetTypes[idx];
                    return ChoiceChip(
                      label: Text(type),
                      selected: _selectedType == type,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedType = type),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: vehiclesAsync.when(
            loading: () => const LoadingSkeletonList(count: 3),
            error: (e, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'Could not load 4x4 fleet',
              subtitle: e.toString(),
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(vehiclesProvider),
            ),
            data: (vehicles) {
              final filtered = _selectedType == 'All'
                  ? vehicles
                  : vehicles.where((v) {
                      final q = _selectedType.toLowerCase();
                      return v.type.toLowerCase().contains(q) ||
                          v.name.toLowerCase().contains(q);
                    }).toList();

              if (filtered.isEmpty) {
                return EmptyStateView(
                  icon: Icons.directions_car_outlined,
                  title: 'No vehicles in this category',
                  subtitle: 'Show all fleet categories to see available 4x4s.',
                  actionLabel: 'Show All Fleet',
                  onAction: () => setState(() => _selectedType = 'All'),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(vehiclesProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, idx) {
                    final v = filtered[idx];
                    return VehicleCard(
                      vehicle: v,
                      onBook: () => context.push(
                        '/booking/new',
                        extra: BookingDraft(
                          itemType: 'transport',
                          itemId: v.id,
                          itemTitle: v.name,
                          subtitle: '${v.capacity} · ${v.driverName}',
                          unitPricePkr: v.pricePerDay,
                          unitLabel: 'per day',
                          defaultDurationDays: 4,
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
