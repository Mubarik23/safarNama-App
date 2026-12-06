import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../models/travel_models.dart';
import 'editorial_widgets.dart';

class TourCard extends StatelessWidget {
  final Tour tour;
  final VoidCallback onTap;
  final VoidCallback onBook;

  const TourCard({
    super.key,
    required this.tour,
    required this.onTap,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetworkCoverImage(
                  imageUrl: tour.coverImage,
                  height: 185,
                  fallbackLabel: tour.destinationName,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: StatusChip(
                    label: tour.badge.isNotEmpty ? tour.badge : '${tour.days} Days',
                    statusType: 'open',
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xD9141311),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      '${tour.days}D / ${tour.nights}N',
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
            Divider(height: 1, color: p.borderSubtle),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.place_outlined, size: 14, color: p.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${tour.destinationName} · ${tour.region}',
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.star_rounded, size: 15, color: p.gold),
                      const SizedBox(width: 2),
                      Text(
                        tour.rating.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(tour.title, style: textTheme.titleLarge),
                  const SizedBox(height: 6),
                  Text(
                    tour.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Divider(color: p.borderSubtle),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PER TRAVELLER', style: textTheme.labelSmall),
                          Text(
                            AppFormatters.pkr(tour.pricePkr),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      PrimaryButton(
                        label: 'Book Tour',
                        onPressed: onBook,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HotelCard extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback onTap;
  final VoidCallback onBook;

  const HotelCard({
    super.key,
    required this.hotel,
    required this.onTap,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                NetworkCoverImage(
                  imageUrl: hotel.imageUrl,
                  height: 175,
                  fallbackLabel: hotel.name,
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: StatusChip(label: hotel.type, statusType: 'open'),
                ),
              ],
            ),
            Divider(height: 1, color: p.borderSubtle),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 14, color: p.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hotel.destinationName,
                          style: textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.star_rounded, size: 15, color: p.gold),
                      const SizedBox(width: 2),
                      Text(
                        hotel.rating.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(hotel.name, style: textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: hotel.amenities.take(3).map((amenity) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: p.bgElevated,
                          border: Border.all(color: p.borderSubtle),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          amenity,
                          style: TextStyle(fontSize: 11, color: p.textSecondary),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Divider(color: p.borderSubtle),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('NIGHTLY RATE', style: textTheme.labelSmall),
                          Text(
                            AppFormatters.pkr(hotel.pricePerNight),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      PrimaryButton(
                        label: 'Reserve Stay',
                        onPressed: onBook,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback onBook;

  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              NetworkCoverImage(
                imageUrl: vehicle.imageUrl,
                height: 170,
                fallbackLabel: vehicle.name,
              ),
              Positioned(
                top: 10,
                left: 10,
                child: StatusChip(label: vehicle.type, statusType: 'open'),
              ),
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xD9141311),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.people_outline, size: 13, color: Color(0xFFEDE8DC)),
                      const SizedBox(width: 4),
                      Text(
                        vehicle.capacity,
                        style: const TextStyle(
                          color: Color(0xFFEDE8DC),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Divider(height: 1, color: p.borderSubtle),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vehicle.name, style: textTheme.titleLarge),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.verified_user_outlined, size: 14, color: p.primary),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        vehicle.driverIncluded
                            ? '${vehicle.driverName} Included'
                            : 'Self-Drive Rental',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: p.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Terrain: ${vehicle.terrainSuitability}',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: vehicle.features.take(3).map((feature) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.bgElevated,
                        border: Border.all(color: p.borderSubtle),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        feature,
                        style: TextStyle(fontSize: 11, color: p.textSecondary),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Divider(color: p.borderSubtle),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DAILY RATE', style: textTheme.labelSmall),
                        Text(
                          '${AppFormatters.pkr(vehicle.pricePerDay)}/day',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    PrimaryButton(
                      label: 'Book 4x4',
                      onPressed: onBook,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
