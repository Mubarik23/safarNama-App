import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/supabase_client.dart';
import '../models/travel_models.dart';
import 'pakistan_seed_data.dart';

class CatalogRepository {
  const CatalogRepository();

  Future<List<Destination>> fetchDestinations() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client.from('destinations').select().order('name');
        if (rows.isNotEmpty) {
          return rows.map((r) => Destination.fromMap(r)).toList();
        }
      } catch (e) {
        debugPrint('[CatalogRepository] destinations fallback: $e');
      }
    }
    return PakistanSeedData.destinations;
  }

  Future<List<Tour>> fetchTours() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client.from('tours').select().order('price_pkr');
        if (rows.isNotEmpty) {
          return rows.map((r) => Tour.fromMap(r)).toList();
        }
      } catch (e) {
        debugPrint('[CatalogRepository] tours fallback: $e');
      }
    }
    return PakistanSeedData.tours;
  }

  Future<List<Hotel>> fetchHotels() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client.from('hotels').select().order('rating', ascending: false);
        if (rows.isNotEmpty) {
          return rows.map((r) => Hotel.fromMap(r)).toList();
        }
      } catch (e) {
        debugPrint('[CatalogRepository] hotels fallback: $e');
      }
    }
    return PakistanSeedData.hotels;
  }

  Future<List<Vehicle>> fetchVehicles() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client.from('vehicles').select().order('price_per_day');
        if (rows.isNotEmpty) {
          return rows.map((r) => Vehicle.fromMap(r)).toList();
        }
      } catch (e) {
        debugPrint('[CatalogRepository] vehicles fallback: $e');
      }
    }
    return PakistanSeedData.vehicles;
  }

  Future<List<RoadAlert>> fetchRoadAlerts() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final rows = await client.from('road_status').select().order('updated_at', ascending: false);
        if (rows.isNotEmpty) {
          return rows.map((r) => RoadAlert.fromMap(r)).toList();
        }
      } catch (e) {
        debugPrint('[CatalogRepository] road_status fallback: $e');
      }
    }
    return PakistanSeedData.roadAlerts();
  }

  /// Subscribes to Supabase Realtime `road_status` table when configured,
  /// or emits the local NHMP road advisories snapshot immediately.
  Stream<List<RoadAlert>> watchRoadAlerts() async* {
    final initial = await fetchRoadAlerts();
    yield initial;

    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        yield* client
            .from('road_status')
            .stream(primaryKey: ['id'])
            .map((rows) => rows.isNotEmpty
                ? rows.map((r) => RoadAlert.fromMap(r)).toList()
                : initial);
      } catch (e) {
        debugPrint('[CatalogRepository] realtime stream fallback: $e');
      }
    }
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  return const CatalogRepository();
});

final destinationsProvider = FutureProvider<List<Destination>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchDestinations();
});

final toursProvider = FutureProvider<List<Tour>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchTours();
});

final hotelsProvider = FutureProvider<List<Hotel>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchHotels();
});

final vehiclesProvider = FutureProvider<List<Vehicle>>((ref) {
  return ref.watch(catalogRepositoryProvider).fetchVehicles();
});

final roadAlertsProvider = StreamProvider<List<RoadAlert>>((ref) {
  return ref.watch(catalogRepositoryProvider).watchRoadAlerts();
});

/// Shared destination filter synced between Home chips and Tours/Stays tabs.
final selectedDestinationProvider = StateProvider<String>((ref) => 'all');
