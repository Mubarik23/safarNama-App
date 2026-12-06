import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class TourDetailScreen extends ConsumerStatefulWidget {
  final String tourId;

  const TourDetailScreen({super.key, required this.tourId});

  @override
  ConsumerState<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends ConsumerState<TourDetailScreen> {
  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final toursAsync = ref.watch(toursProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Expedition Details')),
      body: toursAsync.when(
        loading: () => const LoadingSkeletonList(count: 2),
        error: (e, _) => EmptyStateView(
          icon: Icons.error_outline,
          title: 'Failed to load tour',
          subtitle: e.toString(),
        ),
        data: (tours) {
          final tour = tours.where((t) => t.id == widget.tourId).firstOrNull;
          if (tour == null) {
            return EmptyStateView(
              icon: Icons.search_off,
              title: 'Tour not found',
              subtitle: 'This tour package may have been updated.',
              actionLabel: 'Back to Tours',
              onAction: () => context.go('/tours'),
            );
          }

          final gallery = tour.images.isNotEmpty ? tour.images : [''];

          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    // Image Gallery
                    SizedBox(
                      height: 230,
                      child: Stack(
                        children: [
                          PageView.builder(
                            itemCount: gallery.length,
                            onPageChanged: (i) => setState(() => _imageIndex = i),
                            itemBuilder: (_, idx) => NetworkCoverImage(
                              imageUrl: gallery[idx],
                              height: 230,
                              fallbackLabel: tour.destinationName,
                            ),
                          ),
                          if (gallery.length > 1)
                            Positioned(
                              bottom: 10,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xCC141311),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: Text(
                                  '${_imageIndex + 1} / ${gallery.length}',
                                  style: const TextStyle(
                                    color: Color(0xFFEDE8DC),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              StatusChip(
                                label: tour.badge.isNotEmpty ? tour.badge : tour.category,
                                statusType: 'open',
                              ),
                              StatusChip(
                                label: '${tour.availableSeats} seats open',
                                statusType: 'restricted',
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(tour.title, style: textTheme.displayMedium),
                          const SizedBox(height: 6),
                          Text(
                            '${tour.destinationName} · ${tour.region} · ★ ${tour.rating} (${tour.reviewsCount} reviews)',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          Text(tour.description, style: textTheme.bodyLarge),
                          const SizedBox(height: 18),

                          // Specs Grid
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                children: [
                                  _SpecRow(
                                    icon: Icons.schedule,
                                    label: 'Duration',
                                    value: '${tour.days} Days / ${tour.nights} Nights',
                                  ),
                                  Divider(height: 16, color: p.borderSubtle),
                                  _SpecRow(
                                    icon: Icons.terrain_outlined,
                                    label: 'Difficulty',
                                    value: tour.difficulty,
                                  ),
                                  Divider(height: 16, color: p.borderSubtle),
                                  _SpecRow(
                                    icon: Icons.directions_bus_outlined,
                                    label: 'Transport',
                                    value: tour.transportType,
                                  ),
                                  Divider(height: 16, color: p.borderSubtle),
                                  _SpecRow(
                                    icon: Icons.hotel_outlined,
                                    label: 'Stays',
                                    value: tour.hotelCategory,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          if (tour.itinerary.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            Text('Day-by-Day Itinerary', style: textTheme.headlineMedium),
                            const SizedBox(height: 10),
                            ...tour.itinerary.map((day) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Card(
                                  child: ExpansionTile(
                                    initiallyExpanded: day.day == 1,
                                    title: Text(
                                      'Day ${day.day}: ${day.title}',
                                      style: textTheme.titleMedium,
                                    ),
                                    childrenPadding:
                                        const EdgeInsets.fromLTRB(16, 0, 16, 14),
                                    children: [
                                      if (day.stops.isNotEmpty)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            'Stops: ${day.stops.join(' • ')}',
                                            style: textTheme.bodyMedium,
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          'Stay: ${day.stay}  |  Meals: ${day.meals}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],

                          if (tour.inclusions.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Text('What\'s Included', style: textTheme.headlineMedium),
                            const SizedBox(height: 8),
                            ...tour.inclusions.map((inc) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.check_circle_outline,
                                          size: 16, color: p.primary),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(inc, style: textTheme.bodyMedium),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: BoxDecoration(
                  color: p.bgCard,
                  border: Border(top: BorderSide(color: p.borderSubtle)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('PACKAGE RATE', style: textTheme.labelSmall),
                          Text(
                            '${AppFormatters.pkr(tour.pricePkr)} / person',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      PrimaryButton(
                        label: 'Book Expedition',
                        icon: Icons.arrow_forward,
                        onPressed: () => context.push(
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
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SpecRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Icon(icon, size: 17, color: p.primary),
        const SizedBox(width: 8),
        SizedBox(
          width: 82,
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, color: p.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: p.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
