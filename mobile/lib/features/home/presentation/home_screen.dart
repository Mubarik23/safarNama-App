import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/catalog_cards.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const List<Map<String, String>> _quickDestinations = [
    {'id': 'all', 'label': 'All Pakistan'},
    {'id': 'hunza', 'label': 'Hunza'},
    {'id': 'skardu', 'label': 'Skardu'},
    {'id': 'swat', 'label': 'Swat'},
    {'id': 'kumrat', 'label': 'Kumrat'},
    {'id': 'gwadar', 'label': 'Gwadar'},
    {'id': 'kashmir', 'label': 'Kashmir'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final selectedDest = ref.watch(selectedDestinationProvider);
    final destinationsAsync = ref.watch(destinationsProvider);
    final toursAsync = ref.watch(toursProvider);
    final roadsAsync = ref.watch(roadAlertsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(destinationsProvider);
        ref.invalidate(toursProvider);
        ref.invalidate(roadAlertsProvider);
      },
      child: CustomScrollView(
        slivers: [
          // 1. Live Northern Roads Ticker Banner
          SliverToBoxAdapter(
            child: roadsAsync.when(
              data: (alerts) => alerts.isEmpty
                  ? const SizedBox.shrink()
                  : _RoadsTickerBanner(
                      alerts: alerts,
                      onTap: () => context.go('/roads'),
                    ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // 2. Editorial Masthead Hero
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.borderSubtle)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionKicker(
                    label: 'Field Registry · Domestic Pakistan',
                    icon: Icons.compass_calibration_outlined,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Verified valleys, mountain stays & highway clearance.',
                    style: textTheme.displayMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Plan expeditions across Gilgit-Baltistan, Khyber Pakhtunkhwa, Azad Kashmir, and the Makran Coast with transparent PKR rates.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      PrimaryButton(
                        label: 'Explore Tours',
                        icon: Icons.landscape_outlined,
                        onPressed: () => context.go('/tours'),
                      ),
                      EditorialOutlineButton(
                        label: 'Pakistan Map',
                        icon: Icons.map_outlined,
                        onPressed: () => context.push('/map'),
                      ),
                      EditorialOutlineButton(
                        label: 'My Bookings',
                        icon: Icons.receipt_long_outlined,
                        onPressed: () => context.push('/bookings'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. Destination Filter Chips
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Filter by Region', style: textTheme.headlineMedium),
                      if (selectedDest != 'all')
                        TextButton(
                          onPressed: () =>
                              ref.read(selectedDestinationProvider.notifier).state = 'all',
                          child: const Text('Reset'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickDestinations.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, idx) {
                        final item = _quickDestinations[idx];
                        final isSelected = selectedDest == item['id'];
                        return ChoiceChip(
                          label: Text(item['label']!),
                          selected: isSelected,
                          showCheckmark: false,
                          onSelected: (_) {
                            ref.read(selectedDestinationProvider.notifier).state =
                                item['id']!;
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Horizontal Destination Cards
          SliverToBoxAdapter(
            child: destinationsAsync.when(
              loading: () => const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (_, __) => const SizedBox.shrink(),
              data: (destinations) {
                final filtered = selectedDest == 'all'
                    ? destinations
                    : destinations.where((d) => d.id == selectedDest).toList();
                if (filtered.isEmpty) return const SizedBox.shrink();

                return SizedBox(
                  height: 215,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    scrollDirection: Axis.horizontal,
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (ctx, idx) {
                      final dest = filtered[idx];
                      return _DestinationSpotlightCard(
                        destination: dest,
                        onTap: () {
                          ref.read(selectedDestinationProvider.notifier).state = dest.id;
                          context.go('/tours');
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // 5. Featured Tours Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Featured Expeditions', style: textTheme.headlineLarge),
                  TextButton(
                    onPressed: () => context.go('/tours'),
                    child: Text(
                      'All Tours →',
                      style: TextStyle(color: p.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 6. Featured Tour Cards
          toursAsync.when(
            loading: () => const SliverToBoxAdapter(
              child: LoadingSkeletonList(count: 2),
            ),
            error: (err, _) => SliverToBoxAdapter(
              child: EmptyStateView(
                icon: Icons.cloud_off_outlined,
                title: 'Unable to load tours',
                subtitle: err.toString(),
                actionLabel: 'Retry',
                onAction: () => ref.invalidate(toursProvider),
              ),
            ),
            data: (tours) {
              final visibleTours = selectedDest == 'all'
                  ? tours.take(4).toList()
                  : tours.where((t) => t.destinationId == selectedDest).toList();

              if (visibleTours.isEmpty) {
                return SliverToBoxAdapter(
                  child: EmptyStateView(
                    icon: Icons.search_off,
                    title: 'No tours in this filter',
                    subtitle: 'Show all destinations to see available guided departures.',
                    actionLabel: 'Show All Pakistan',
                    onAction: () =>
                        ref.read(selectedDestinationProvider.notifier).state = 'all',
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverList.separated(
                  itemCount: visibleTours.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (ctx, idx) {
                    final tour = visibleTours[idx];
                    return TourCard(
                      tour: tour,
                      onTap: () => context.push('/tours/${tour.id}'),
                      onBook: () => context.push(
                        '/booking/new',
                        extra: BookingDraft(
                          itemType: 'tour',
                          itemId: tour.id,
                          itemTitle: tour.title,
                          subtitle: '${tour.days}D/${tour.nights}N · ${tour.destinationName}',
                          unitPricePkr: tour.pricePkr,
                          unitLabel: 'per traveller',
                          defaultDurationDays: tour.days,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoadsTickerBanner extends StatefulWidget {
  final List<RoadAlert> alerts;
  final VoidCallback onTap;

  const _RoadsTickerBanner({
    required this.alerts,
    required this.onTap,
  });

  @override
  State<_RoadsTickerBanner> createState() => _RoadsTickerBannerState();
}

class _RoadsTickerBannerState extends State<_RoadsTickerBanner> {
  int _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.alerts.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (mounted) {
          setState(() => _index = (_index + 1) % widget.alerts.length);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final alert = widget.alerts[_index % widget.alerts.length];

    Color dotColor = p.primary;
    if (alert.status == 'restricted') dotColor = p.gold;
    if (alert.status == 'closed') dotColor = p.ruby;

    return InkWell(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8.5),
        decoration: BoxDecoration(
          color: p.bgDarker,
          border: Border(bottom: BorderSide(color: p.borderSubtle)),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Align(
                  key: ValueKey(alert.id),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${alert.roadName}: ${alert.statusLabel} (${alert.temperature})',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, size: 16, color: p.textMuted),
          ],
        ),
      ),
    );
  }
}

class _DestinationSpotlightCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;

  const _DestinationSpotlightCard({
    required this.destination,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 255,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  NetworkCoverImage(
                    imageUrl: destination.coverImage,
                    height: 105,
                    fallbackLabel: destination.name,
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: StatusChip(label: destination.badge, statusType: 'open'),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${destination.region} · ${destination.altitude}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'From ${AppFormatters.pkr(destination.averageTourPrice)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
