import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class HotelDetailScreen extends ConsumerWidget {
  final String hotelId;

  const HotelDetailScreen({super.key, required this.hotelId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hotelsAsync = ref.watch(hotelsProvider);
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Stay Details')),
      body: hotelsAsync.when(
        loading: () => const LoadingSkeletonList(count: 2),
        error: (e, _) => EmptyStateView(
          icon: Icons.error_outline,
          title: 'Failed to load property',
          subtitle: e.toString(),
        ),
        data: (hotels) {
          final hotel = hotels.where((h) => h.id == hotelId).firstOrNull;
          if (hotel == null) {
            return EmptyStateView(
              icon: Icons.cabin_outlined,
              title: 'Stay not found',
              subtitle: 'Return to the Stays catalogue.',
              actionLabel: 'Back to Stays',
              onAction: () => context.go('/hotels'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    NetworkCoverImage(
                      imageUrl: hotel.imageUrl,
                      height: 220,
                      fallbackLabel: hotel.name,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              StatusChip(label: hotel.type, statusType: 'open'),
                              StatusChip(
                                label: '${hotel.availableRooms} rooms left',
                                statusType: 'restricted',
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(hotel.name, style: textTheme.displayMedium),
                          const SizedBox(height: 6),
                          Text(
                            '${hotel.destinationName} · ★ ${hotel.rating} (${hotel.reviewsCount} stays)',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: 18),
                          Text('Room Categories', style: textTheme.headlineMedium),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: hotel.roomTypes.map((room) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: p.bgElevated,
                                  border: Border.all(color: p.borderSubtle),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(room, style: textTheme.titleSmall),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 20),
                          Text('Verified Mountain Amenities', style: textTheme.headlineMedium),
                          const SizedBox(height: 10),
                          ...hotel.amenities.map((a) => Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Row(
                                  children: [
                                    Icon(Icons.check_circle_outline,
                                        size: 16, color: p.primary),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(a, style: textTheme.bodyMedium)),
                                  ],
                                ),
                              )),
                          const SizedBox(height: 16),
                          EditorialOutlineButton(
                            label: 'View Location on Pakistan Map',
                            icon: Icons.map_outlined,
                            onPressed: () => context.push('/map'),
                          ),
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
                          Text('NIGHTLY TARIFF', style: textTheme.labelSmall),
                          Text(
                            '${AppFormatters.pkr(hotel.pricePerNight)} / night',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      PrimaryButton(
                        label: 'Reserve Stay',
                        icon: Icons.arrow_forward,
                        onPressed: () => context.push(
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
