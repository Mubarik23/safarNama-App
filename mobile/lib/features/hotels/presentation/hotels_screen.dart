import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/catalog_cards.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class HotelsScreen extends ConsumerStatefulWidget {
  const HotelsScreen({super.key});

  @override
  ConsumerState<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends ConsumerState<HotelsScreen> {
  double _maxNightlyPkr = 60000;
  String _selectedAmenity = 'All';

  static const List<String> _amenityFilters = [
    'All',
    'Heated Rooms',
    'High-Speed Wi-Fi',
    'Breakfast Included',
    'Power Backup',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final hotelsAsync = ref.watch(hotelsProvider);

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
                  Text('Mountain Stays & Pods', style: textTheme.headlineLarge),
                  Text(
                    '≤ ${AppFormatters.pkr(_maxNightlyPkr)}',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: p.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _maxNightlyPkr,
                min: 20000,
                max: 60000,
                divisions: 8,
                activeColor: p.primary,
                onChanged: (v) => setState(() => _maxNightlyPkr = v),
              ),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _amenityFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final amenity = _amenityFilters[idx];
                    return ChoiceChip(
                      label: Text(amenity),
                      selected: _selectedAmenity == amenity,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedAmenity = amenity),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: hotelsAsync.when(
            loading: () => const LoadingSkeletonList(count: 3),
            error: (e, _) => EmptyStateView(
              icon: Icons.error_outline,
              title: 'Could not load stays',
              subtitle: e.toString(),
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(hotelsProvider),
            ),
            data: (hotels) {
              final filtered = hotels.where((h) {
                final withinBudget = h.pricePerNight <= _maxNightlyPkr;
                final hasAmenity = _selectedAmenity == 'All' ||
                    h.amenities.any(
                      (a) => a.toLowerCase().contains(_selectedAmenity.toLowerCase()),
                    );
                return withinBudget && hasAmenity;
              }).toList();

              if (filtered.isEmpty) {
                return EmptyStateView(
                  icon: Icons.cabin_outlined,
                  title: 'No stays match this filter',
                  subtitle: 'Increase your nightly budget or clear the amenity filter.',
                  actionLabel: 'Reset Stay Filters',
                  onAction: () => setState(() {
                    _maxNightlyPkr = 60000;
                    _selectedAmenity = 'All';
                  }),
                );
              }

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(hotelsProvider),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (_, idx) {
                    final hotel = filtered[idx];
                    return HotelCard(
                      hotel: hotel,
                      onTap: () => context.push('/hotels/${hotel.id}'),
                      onBook: () => context.push(
                        '/booking/new',
                        extra: BookingDraft(
                          itemType: 'hotel',
                          itemId: hotel.id,
                          itemTitle: hotel.name,
                          subtitle: '${hotel.type} · ${hotel.destinationName}',
                          unitPricePkr: hotel.pricePerNight,
                          unitLabel: 'per night',
                          defaultDurationDays: 2,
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
