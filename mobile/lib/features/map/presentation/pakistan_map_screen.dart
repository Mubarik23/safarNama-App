import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/data/catalog_repository.dart';
import '../../../shared/data/pakistan_seed_data.dart';
import '../../../shared/models/travel_models.dart';
import '../../../shared/widgets/editorial_widgets.dart';

class PakistanMapScreen extends ConsumerStatefulWidget {
  const PakistanMapScreen({super.key});

  @override
  ConsumerState<PakistanMapScreen> createState() => _PakistanMapScreenState();
}

class _PakistanMapScreenState extends ConsumerState<PakistanMapScreen> {
  final MapController _mapController = MapController();
  String _layer = 'all'; // all | destinations | hotels | roads

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final destinations =
        ref.watch(destinationsProvider).valueOrNull ?? PakistanSeedData.destinations;
    final hotels = ref.watch(hotelsProvider).valueOrNull ?? PakistanSeedData.hotels;
    final roads =
        ref.watch(roadAlertsProvider).valueOrNull ?? PakistanSeedData.roadAlerts();

    final markers = <Marker>[];

    if (_layer == 'all' || _layer == 'destinations') {
      for (final d in destinations) {
        markers.add(
          Marker(
            point: LatLng(d.lat, d.lng),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showDestinationSheet(d),
              child: _PinBadge(
                icon: Icons.landscape,
                color: p.primary,
              ),
            ),
          ),
        );
      }
    }

    if (_layer == 'all' || _layer == 'hotels') {
      for (final h in hotels) {
        markers.add(
          Marker(
            point: LatLng(h.lat, h.lng),
            width: 36,
            height: 36,
            child: GestureDetector(
              onTap: () => _showHotelSheet(h),
              child: _PinBadge(
                icon: Icons.cabin,
                color: p.gold,
              ),
            ),
          ),
        );
      }
    }

    if (_layer == 'all' || _layer == 'roads') {
      for (final r in roads) {
        final color = r.status == 'closed'
            ? p.ruby
            : (r.status == 'restricted' ? p.gold : p.primary);
        markers.add(
          Marker(
            point: LatLng(r.lat, r.lng),
            width: 36,
            height: 36,
            child: GestureDetector(
              onTap: () => _showRoadSheet(r),
              child: _PinBadge(
                icon: r.status == 'closed' ? Icons.block : Icons.alt_route,
                color: color,
              ),
            ),
          ),
        );
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pakistan Spatial Map')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: AppConstants.pakistanCenter,
              initialZoom: 5.7,
              minZoom: 4.5,
              maxZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: AppConstants.osmTileUrl,
                userAgentPackageName: AppConstants.osmUserAgentPackage,
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in const [
                    ('all', 'All Pins'),
                    ('destinations', 'Valleys'),
                    ('hotels', 'Stays'),
                    ('roads', 'Road Status'),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.$2),
                        selected: _layer == item.$1,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _layer = item.$1),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 20,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'map_north',
                  tooltip: 'Focus Northern Valleys',
                  backgroundColor: p.bgCard,
                  foregroundColor: p.textPrimary,
                  onPressed: () => _mapController.move(
                    AppConstants.northernCorridorCenter,
                    7.4,
                  ),
                  child: const Icon(Icons.terrain),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'map_reset',
                  tooltip: 'Reset Pakistan Overview',
                  backgroundColor: p.bgCard,
                  foregroundColor: p.textPrimary,
                  onPressed: () => _mapController.move(
                    AppConstants.pakistanCenter,
                    5.7,
                  ),
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDestinationSheet(Destination d) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(label: d.region, statusType: 'open'),
            const SizedBox(height: 8),
            Text(d.name, style: Theme.of(ctx).textTheme.headlineLarge),
            const SizedBox(height: 4),
            Text(d.tagline, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              'Altitude: ${d.altitude} · Road: ${d.roadStatus}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Browse ${d.name} Tours',
              fullWidth: true,
              onPressed: () {
                ref.read(selectedDestinationProvider.notifier).state = d.id;
                Navigator.pop(ctx);
                context.go('/tours');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHotelSheet(Hotel h) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(label: h.type, statusType: 'open'),
            const SizedBox(height: 8),
            Text(h.name, style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              '${h.destinationName} · ${AppFormatters.pkr(h.pricePerNight)}/night',
              style: Theme.of(ctx).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'View Stay Details',
              fullWidth: true,
              onPressed: () {
                Navigator.pop(ctx);
                context.push('/hotels/${h.id}');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRoadSheet(RoadAlert r) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusChip(label: r.statusLabel, statusType: r.status),
            const SizedBox(height: 8),
            Text(r.roadName, style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(r.section, style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(r.note, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Text(
              'Weather: ${r.weather} (${r.temperature}) · Vehicles: ${r.suitableVehicles}',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PinBadge extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _PinBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFF6F4EE), width: 2),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 17, color: const Color(0xFFF6F4EE)),
    );
  }
}
