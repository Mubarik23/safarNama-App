import 'package:flutter/foundation.dart';

import '../../../core/supabase_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/models/travel_models.dart';

class AiItineraryDay {
  final int day;
  final String title;
  final String morning;
  final String afternoon;
  final String evening;
  final String stay;
  final int estimatedCostPkr;

  const AiItineraryDay({
    required this.day,
    required this.title,
    required this.morning,
    required this.afternoon,
    required this.evening,
    required this.stay,
    required this.estimatedCostPkr,
  });

  factory AiItineraryDay.fromMap(Map<String, dynamic> m, {int fallbackDay = 1}) {
    return AiItineraryDay(
      day: (m['day'] as num?)?.toInt() ?? fallbackDay,
      title: (m['title'] ?? 'Day $fallbackDay Exploration').toString(),
      morning: (m['morning'] ?? 'Scenic morning departure and sightseeing.').toString(),
      afternoon: (m['afternoon'] ?? 'Afternoon local highlights and cultural lunch.').toString(),
      evening: (m['evening'] ?? 'Evening bazaar walk and dinner at accommodation.').toString(),
      stay: (m['stay'] ?? 'Verified partner lodge').toString(),
      estimatedCostPkr: (m['estimated_cost_pkr'] as num?)?.toInt() ??
          (m['estimatedCostPkr'] as num?)?.toInt() ??
          12000,
    );
  }
}

class ItineraryBudget {
  final int stayPkr;
  final int transportPkr;
  final int foodPkr;
  final int activitiesPkr;
  final int totalPkr;
  final int perPersonPkr;

  const ItineraryBudget({
    required this.stayPkr,
    required this.transportPkr,
    required this.foodPkr,
    required this.activitiesPkr,
    required this.totalPkr,
    required this.perPersonPkr,
  });

  factory ItineraryBudget.fromMap(Map<String, dynamic> m, {required int travelersCount}) {
    final stay = (m['stay_pkr'] as num?)?.toInt() ?? (m['stayPkr'] as num?)?.toInt() ?? 0;
    final transport =
        (m['transport_pkr'] as num?)?.toInt() ?? (m['transportPkr'] as num?)?.toInt() ?? 0;
    final food = (m['food_pkr'] as num?)?.toInt() ?? (m['foodPkr'] as num?)?.toInt() ?? 0;
    final activities =
        (m['activities_pkr'] as num?)?.toInt() ?? (m['activitiesPkr'] as num?)?.toInt() ?? 0;
    final sum = stay + transport + food + activities;
    final total = (m['total_pkr'] as num?)?.toInt() ??
        (m['totalPkr'] as num?)?.toInt() ??
        sum;
    final safeCount = travelersCount < 1 ? 1 : travelersCount;
    final perPerson = (m['per_person_pkr'] as num?)?.toInt() ??
        (m['perPersonPkr'] as num?)?.toInt() ??
        (total / safeCount).round();

    return ItineraryBudget(
      stayPkr: stay,
      transportPkr: transport,
      foodPkr: food,
      activitiesPkr: activities,
      totalPkr: total,
      perPersonPkr: perPerson,
    );
  }
}

class GeneratedItinerary {
  final String destinationId;
  final String destinationName;
  final String region;
  final int days;
  final int travelersCount;
  final String travelerGroup;
  final String comfortTier;
  final String departureCity;
  final String source; // 'gemini_edge' | 'verified_local'
  final String summary;
  final String roadAdvisory;
  final String bestSeason;
  final String altitude;
  final List<String> packingTips;
  final List<AiItineraryDay> schedule;
  final ItineraryBudget budget;

  const GeneratedItinerary({
    required this.destinationId,
    required this.destinationName,
    required this.region,
    required this.days,
    required this.travelersCount,
    required this.travelerGroup,
    required this.comfortTier,
    required this.departureCity,
    required this.source,
    required this.summary,
    required this.roadAdvisory,
    required this.bestSeason,
    required this.altitude,
    required this.packingTips,
    required this.schedule,
    required this.budget,
  });

  bool get isCloudAi => source == 'gemini_edge';

  factory GeneratedItinerary.fromEdgeMap(
    Map<String, dynamic> m, {
    required Destination destination,
    required int days,
    required int travelersCount,
    required String travelerGroup,
    required String comfortTier,
    required String departureCity,
    required String fallbackRoadAdvisory,
  }) {
    final rawSchedule = m['schedule'] as List? ?? const [];
    final parsedSchedule = <AiItineraryDay>[];
    for (var i = 0; i < rawSchedule.length; i++) {
      final item = rawSchedule[i];
      if (item is Map) {
        parsedSchedule.add(
          AiItineraryDay.fromMap(
            Map<String, dynamic>.from(item),
            fallbackDay: i + 1,
          ),
        );
      }
    }

    final rawTips = m['packing_tips'] ?? m['packingTips'];
    final tips = rawTips is List
        ? rawTips.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : AiPlannerService.defaultPackingTips(destination);

    final rawBudget = m['budget'];
    final parsedBudget = rawBudget is Map
        ? ItineraryBudget.fromMap(
            Map<String, dynamic>.from(rawBudget),
            travelersCount: travelersCount,
          )
        : AiPlannerService.estimateBudget(
            destination: destination,
            days: days,
            travelersCount: travelersCount,
            comfortTier: comfortTier,
            departureCity: departureCity,
          );

    return GeneratedItinerary(
      destinationId: destination.id,
      destinationName: destination.name,
      region: destination.region,
      days: days,
      travelersCount: travelersCount,
      travelerGroup: travelerGroup,
      comfortTier: comfortTier,
      departureCity: departureCity,
      source: 'gemini_edge',
      summary: (m['summary'] ??
              '$days-day $comfortTier expedition to ${destination.name} from $departureCity.')
          .toString(),
      roadAdvisory: (m['road_advisory'] ??
              m['roadAdvisory'] ??
              fallbackRoadAdvisory)
          .toString(),
      bestSeason: destination.bestSeason,
      altitude: destination.altitude,
      packingTips: tips,
      schedule: parsedSchedule,
      budget: parsedBudget,
    );
  }

  String toShareableText() {
    final buf = StringBuffer()
      ..writeln('SafarNama PK — $days-Day $destinationName Itinerary')
      ..writeln(
        'Region: $region | Group: $travelerGroup ($travelersCount pax) | Tier: $comfortTier | From: $departureCity',
      )
      ..writeln('Estimated Total: ${AppFormatters.pkr(budget.totalPkr)} (${AppFormatters.pkr(budget.perPersonPkr)} / traveller)')
      ..writeln('Road Advisory: $roadAdvisory')
      ..writeln();

    for (final d in schedule) {
      buf
        ..writeln('Day ${d.day}: ${d.title}')
        ..writeln('  Morning: ${d.morning}')
        ..writeln('  Afternoon: ${d.afternoon}')
        ..writeln('  Evening: ${d.evening}')
        ..writeln('  Stay: ${d.stay} (${AppFormatters.pkr(d.estimatedCostPkr)})')
        ..writeln();
    }

    if (packingTips.isNotEmpty) {
      buf.writeln('Packing Checklist:');
      for (final tip in packingTips) {
        buf.writeln('  - $tip');
      }
    }

    return buf.toString().trim();
  }
}

class AiPlannerService {
  const AiPlannerService();

  static const List<String> majorDepartureCities = [
    'Islamabad',
    'Lahore',
    'Karachi',
    'Peshawar',
    'Multan',
    'Faisalabad',
  ];

  static const List<String> balochistanCities = [
    'Quetta',
    'Gwadar',
    'Turbat',
    'Khuzdar',
    'Hub',
    'Chaman',
    'Zhob',
    'Sibi',
    'Loralai',
    'Pishin',
    'Qilla Abdullah',
    'Qilla Saifullah',
    'Ziarat',
    'Mastung',
    'Kalat',
    'Surab',
    'Nushki',
    'Dalbandin',
    'Chagai',
    'Kharan',
    'Washuk',
    'Panjgur',
    'Awaran',
    'Uthal (Lasbela)',
    'Bela',
    'Ormara',
    'Pasni',
    'Jiwani',
    'Gaddani',
    'Dera Murad Jamali',
    'Dera Allah Yar',
    'Usta Muhammad',
    'Sohbatpur',
    'Jhal Magsi',
    'Dhadar (Kachhi)',
    'Dera Bugti',
    'Kohlu',
    'Barkhan',
    'Duki',
    'Harnai',
    'Musakhel',
    'Sherani',
  ];

  static const List<String> allDepartureCities = [
    ...majorDepartureCities,
    ...balochistanCities,
  ];

  static const Set<String> _coastalBalochistanCities = {
    'Gwadar',
    'Turbat',
    'Pasni',
    'Ormara',
    'Jiwani',
    'Panjgur',
    'Awaran',
    'Hub',
    'Uthal (Lasbela)',
    'Bela',
    'Gaddani',
  };

  Future<GeneratedItinerary> generateItinerary({
    required Destination destination,
    required int days,
    required int travelersCount,
    required String travelerGroup,
    required String comfortTier,
    required String departureCity,
    String customNotes = '',
    List<RoadAlert> roadAlerts = const [],
  }) async {
    final advisory = _resolveRoadAdvisory(destination, roadAlerts);
    final client = SupabaseService.clientOrNull;

    if (client != null) {
      try {
        final response = await client.functions
            .invoke(
              'safar-ai-planner',
              body: {
                'destinationId': destination.id,
                'destinationName': destination.name,
                'region': destination.region,
                'altitude': destination.altitude,
                'bestSeason': destination.bestSeason,
                'highlights': destination.highlights,
                'roadAdvisory': advisory,
                'days': days,
                'travelersCount': travelersCount,
                'travelerGroup': travelerGroup,
                'comfortTier': comfortTier,
                'departureCity': departureCity,
                'customNotes': customNotes.trim(),
              },
            )
            .timeout(const Duration(seconds: 12));

        if (response.status == 200 && response.data is Map) {
          final map = Map<String, dynamic>.from(response.data as Map);
          final schedule = map['schedule'];
          if (schedule is List && schedule.isNotEmpty) {
            return GeneratedItinerary.fromEdgeMap(
              map,
              destination: destination,
              days: days,
              travelersCount: travelersCount,
              travelerGroup: travelerGroup,
              comfortTier: comfortTier,
              departureCity: departureCity,
              fallbackRoadAdvisory: advisory,
            );
          }
        }
      } catch (e) {
        debugPrint('[AiPlannerService] Edge Function unavailable, using local planner: $e');
      }
    }

    return generateLocalItinerary(
      destination: destination,
      days: days,
      travelersCount: travelersCount,
      travelerGroup: travelerGroup,
      comfortTier: comfortTier,
      departureCity: departureCity,
      customNotes: customNotes,
      roadAlerts: roadAlerts,
    );
  }

  static GeneratedItinerary generateLocalItinerary({
    required Destination destination,
    required int days,
    required int travelersCount,
    required String travelerGroup,
    required String comfortTier,
    required String departureCity,
    String customNotes = '',
    List<RoadAlert> roadAlerts = const [],
  }) {
    final safeDays = days.clamp(2, 14);
    final safeTravelers = travelersCount.clamp(1, 20);
    final budget = estimateBudget(
      destination: destination,
      days: safeDays,
      travelersCount: safeTravelers,
      comfortTier: comfortTier,
      departureCity: departureCity,
    );

    final advisory = _resolveRoadAdvisory(destination, roadAlerts);
    final highlights = destination.highlights.isNotEmpty
        ? destination.highlights
        : <String>[
            '${destination.name} Main Bazaar',
            'Scenic Valley Viewpoint',
            'Heritage & Cultural Trail',
          ];

    final dailyBudgetAvg = (budget.totalPkr / safeDays).round();
    final stayLabel = switch (comfortTier) {
      'Budget' => 'Verified guesthouse / mountain inn in ${destination.name}',
      'Luxury' => 'Boutique heritage resort in ${destination.name}',
      _ => '3-star mountain lodge in ${destination.name}',
    };

    final schedule = <AiItineraryDay>[];
    for (var day = 1; day <= safeDays; day++) {
      if (day == 1) {
        schedule.add(
          AiItineraryDay(
            day: day,
            title: 'Departure from $departureCity & Arrival in ${destination.name}',
            morning:
                'Early 06:00 AM departure from $departureCity toward ${destination.name} (${destination.region}) with a highway tea & breakfast stop.',
            afternoon:
                'Scenic transit along the main corridor. Check in to your stay, unpack, and hydrate for the ${destination.altitude} altitude.',
            evening:
                'Leisurely stroll through the local bazaar, regional dinner, and driver briefing for tomorrow\'s route.',
            stay: stayLabel,
            estimatedCostPkr: (dailyBudgetAvg * 1.15).round(),
          ),
        );
      } else if (day == safeDays) {
        schedule.add(
          AiItineraryDay(
            day: day,
            title: 'Sunrise Farewell & Return to $departureCity',
            morning:
                'Early breakfast overlooking ${destination.name}, pick up local handicrafts, apricots, or souvenirs.',
            afternoon:
                'Daylight return drive via primary highway with lunch along the river/motorway rest area.',
            evening:
                'Safe evening drop-off in $departureCity and trip wrap-up.',
            stay: 'Return home ($departureCity)',
            estimatedCostPkr: (dailyBudgetAvg * 0.85).round(),
          ),
        );
      } else {
        final primarySpot = highlights[(day - 2) % highlights.length];
        final secondarySpot = highlights[(day - 1) % highlights.length];
        final noteSuffix = customNotes.trim().isNotEmpty
            ? ' Tailored focus: ${customNotes.trim()}.'
            : '';

        schedule.add(
          AiItineraryDay(
            day: day,
            title: 'Explore $primarySpot',
            morning:
                'After breakfast, depart at 08:30 AM for $primarySpot. Best daylight for landscape photography and unhurried exploration.$noteSuffix',
            afternoon:
                'Enjoy a fresh regional lunch nearby, then continue to $secondarySpot and nearby scenic viewpoints before mountain winds pick up.',
            evening:
                'Return before dusk on highland roads, warm tea around camp/lodge terrace, and traditional Pakistani dinner.',
            stay: stayLabel,
            estimatedCostPkr: dailyBudgetAvg,
          ),
        );
      }
    }

    final summary =
        'Curated $safeDays-day $comfortTier itinerary to ${destination.name} (${destination.region}) '
        'for $safeTravelers ${safeTravelers == 1 ? 'traveller' : 'travellers'} ($travelerGroup) '
        'departing from $departureCity.';

    return GeneratedItinerary(
      destinationId: destination.id,
      destinationName: destination.name,
      region: destination.region,
      days: safeDays,
      travelersCount: safeTravelers,
      travelerGroup: travelerGroup,
      comfortTier: comfortTier,
      departureCity: departureCity,
      source: 'verified_local',
      summary: summary,
      roadAdvisory: advisory,
      bestSeason: destination.bestSeason,
      altitude: destination.altitude,
      packingTips: defaultPackingTips(destination),
      schedule: schedule,
      budget: budget,
    );
  }

  static ItineraryBudget estimateBudget({
    required Destination destination,
    required int days,
    required int travelersCount,
    required String comfortTier,
    required String departureCity,
  }) {
    final safeDays = days.clamp(2, 14);
    final safeGuests = travelersCount.clamp(1, 20);
    final rooms = ((safeGuests + 1) ~/ 2).clamp(1, 10);
    final nights = (safeDays - 1).clamp(1, 14);

    final tierMultiplier = switch (comfortTier) {
      'Budget' => 0.72,
      'Luxury' => 1.65,
      _ => 1.0,
    };

    final baseRoomPerNight = 14000 * tierMultiplier;
    final stayPkr = (rooms * nights * baseRoomPerNight).round();

    final isBalochistanOrigin = balochistanCities.contains(departureCity);
    final int cityTransitBonus;
    if (isBalochistanOrigin) {
      if (destination.id == 'gwadar') {
        cityTransitBonus = _coastalBalochistanCities.contains(departureCity) ? 6000 : 11000;
      } else {
        cityTransitBonus = 24000;
      }
    } else {
      cityTransitBonus = switch (departureCity) {
        'Karachi' => 28000,
        'Multan' => 16000,
        'Faisalabad' => 14000,
        'Lahore' => 12000,
        'Peshawar' => 8000,
        _ => 4000, // Islamabad
      };
    }
    final vehiclePerDay = (destination.roadStatus.toLowerCase().contains('4x4') ? 19000 : 14500) *
        (comfortTier == 'Luxury' ? 1.35 : 1.0);
    final transportPkr = ((safeDays * vehiclePerDay) + (cityTransitBonus * safeGuests * 0.4)).round();

    final foodPerPersonPerDay = (2600 * tierMultiplier).round();
    final foodPkr = safeGuests * safeDays * foodPerPersonPerDay;

    final baseActivity = destination.averageTourPrice > 0
        ? (destination.averageTourPrice * 0.14).round()
        : 4500;
    final activitiesPkr = (safeGuests * baseActivity * tierMultiplier).round();

    final totalPkr = stayPkr + transportPkr + foodPkr + activitiesPkr;
    final perPersonPkr = (totalPkr / safeGuests).round();

    return ItineraryBudget(
      stayPkr: stayPkr,
      transportPkr: transportPkr,
      foodPkr: foodPkr,
      activitiesPkr: activitiesPkr,
      totalPkr: totalPkr,
      perPersonPkr: perPersonPkr,
    );
  }

  static List<String> defaultPackingTips(Destination destination) {
    final isCoastal = destination.category.toLowerCase().contains('coastal') ||
        destination.id == 'gwadar';
    if (isCoastal) {
      return const [
        'Original CNIC / Passport for Makran Coastal Highway checkpoints',
        'High-SPF sunscreen, UV sunglasses & breathable cotton layers',
        '2–3L hydration per person & offline maps between Zero Point and Ormara',
        'Cash in PKR (limited ATMs beyond Kund Malir)',
      ];
    }
    return const [
      'Original CNIC / Passport for Gilgit-Baltistan & KKH police checkposts',
      'Layered fleece/windproof jacket (temperatures drop sharply after sunset)',
      'Sturdy hiking/walking shoes, sunscreen & high-altitude lip balm',
      'Cash in PKR & 10,000+ mAh power bank (weak signal in side valleys)',
    ];
  }

  static String _resolveRoadAdvisory(Destination destination, List<RoadAlert> alerts) {
    if (alerts.isNotEmpty) {
      final keyword = destination.name.split(' ').first.toLowerCase();
      for (final alert in alerts) {
        final combined = '${alert.roadName} ${alert.section}'.toLowerCase();
        if (combined.contains(keyword) ||
            (destination.id == 'hunza' && combined.contains('kkh')) ||
            (destination.id == 'skardu' && combined.contains('skardu')) ||
            (destination.id == 'gwadar' && combined.contains('makran'))) {
          return '${alert.roadName}: ${alert.statusLabel} — ${alert.note}';
        }
      }
    }
    return destination.roadStatus.isNotEmpty
        ? destination.roadStatus
        : 'Check live NHMP road clearance before early morning departure.';
  }
}
