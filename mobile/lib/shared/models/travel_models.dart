class Destination {
  final String id;
  final String name;
  final String slug;
  final String region;
  final String tagline;
  final String badge;
  final String category;
  final double lat;
  final double lng;
  final String altitude;
  final String bestSeason;
  final String temperature;
  final String roadStatus;
  final String coverImage;
  final List<String> highlights;
  final int averageTourPrice;
  final double rating;
  final bool featured;

  const Destination({
    required this.id,
    required this.name,
    required this.slug,
    required this.region,
    required this.tagline,
    required this.badge,
    required this.category,
    required this.lat,
    required this.lng,
    required this.altitude,
    required this.bestSeason,
    required this.temperature,
    required this.roadStatus,
    required this.coverImage,
    required this.highlights,
    required this.averageTourPrice,
    required this.rating,
    this.featured = true,
  });

  factory Destination.fromMap(Map<String, dynamic> m) {
    return Destination(
      id: (m['id'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      slug: (m['slug'] ?? m['id'] ?? '').toString(),
      region: (m['region'] ?? '').toString(),
      tagline: (m['tagline'] ?? '').toString(),
      badge: (m['badge'] ?? '').toString(),
      category: (m['category'] ?? 'Mountains & Valleys').toString(),
      lat: (m['lat'] as num?)?.toDouble() ?? 35.0,
      lng: (m['lng'] as num?)?.toDouble() ?? 74.0,
      altitude: (m['altitude'] ?? '').toString(),
      bestSeason: (m['best_season'] ?? '').toString(),
      temperature: (m['temperature'] ?? '').toString(),
      roadStatus: (m['road_status'] ?? '').toString(),
      coverImage: (m['cover_image'] ?? '').toString(),
      highlights: (m['highlights'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      averageTourPrice: (m['average_tour_price'] as num?)?.toInt() ?? 0,
      rating: (m['rating'] as num?)?.toDouble() ?? 4.85,
      featured: m['featured'] as bool? ?? true,
    );
  }
}

class ItineraryDay {
  final int day;
  final String title;
  final List<String> stops;
  final String stay;
  final String meals;

  const ItineraryDay({
    required this.day,
    required this.title,
    required this.stops,
    required this.stay,
    required this.meals,
  });

  factory ItineraryDay.fromMap(Map<String, dynamic> m) {
    return ItineraryDay(
      day: (m['day'] as num?)?.toInt() ?? 1,
      title: (m['title'] ?? '').toString(),
      stops: (m['stops'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      stay: (m['stay'] ?? '').toString(),
      meals: (m['meals'] ?? '').toString(),
    );
  }
}

class Tour {
  final String id;
  final String destinationId;
  final String destinationName;
  final String region;
  final String title;
  final String badge;
  final String category;
  final int pricePkr;
  final int? originalPricePkr;
  final int days;
  final int nights;
  final String difficulty;
  final String transportType;
  final String hotelCategory;
  final String description;
  final List<ItineraryDay> itinerary;
  final List<String> inclusions;
  final List<String> images;
  final int availableSeats;
  final double rating;
  final int reviewsCount;

  const Tour({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.region,
    required this.title,
    required this.badge,
    required this.category,
    required this.pricePkr,
    this.originalPricePkr,
    required this.days,
    required this.nights,
    required this.difficulty,
    required this.transportType,
    required this.hotelCategory,
    required this.description,
    required this.itinerary,
    required this.inclusions,
    required this.images,
    required this.availableSeats,
    required this.rating,
    required this.reviewsCount,
  });

  String get coverImage => images.isNotEmpty ? images.first : '';

  factory Tour.fromMap(Map<String, dynamic> m) {
    final rawItinerary = m['itinerary'];
    final parsedItinerary = <ItineraryDay>[];
    if (rawItinerary is List) {
      for (final item in rawItinerary) {
        if (item is Map<String, dynamic>) {
          parsedItinerary.add(ItineraryDay.fromMap(item));
        } else if (item is Map) {
          parsedItinerary.add(ItineraryDay.fromMap(Map<String, dynamic>.from(item)));
        }
      }
    }

    return Tour(
      id: (m['id'] ?? '').toString(),
      destinationId: (m['destination_id'] ?? '').toString(),
      destinationName: (m['destination_name'] ?? '').toString(),
      region: (m['region'] ?? '').toString(),
      title: (m['title'] ?? '').toString(),
      badge: (m['badge'] ?? '').toString(),
      category: (m['category'] ?? 'Guided Tour').toString(),
      pricePkr: (m['price_pkr'] as num?)?.toInt() ?? 0,
      originalPricePkr: (m['original_price_pkr'] as num?)?.toInt(),
      days: (m['days'] as num?)?.toInt() ?? 5,
      nights: (m['nights'] as num?)?.toInt() ?? 4,
      difficulty: (m['difficulty'] ?? 'Moderate').toString(),
      transportType: (m['transport_type'] ?? '').toString(),
      hotelCategory: (m['hotel_category'] ?? '').toString(),
      description: (m['description'] ?? '').toString(),
      itinerary: parsedItinerary,
      inclusions: (m['inclusions'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      images: (m['images'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      availableSeats: (m['available_seats'] as num?)?.toInt() ?? 8,
      rating: (m['rating'] as num?)?.toDouble() ?? 4.9,
      reviewsCount: (m['reviews_count'] as num?)?.toInt() ?? 100,
    );
  }
}

class Hotel {
  final String id;
  final String destinationId;
  final String destinationName;
  final String name;
  final String type;
  final int pricePerNight;
  final List<String> amenities;
  final List<String> roomTypes;
  final String imageUrl;
  final double lat;
  final double lng;
  final double rating;
  final int reviewsCount;
  final int availableRooms;
  final bool featured;

  const Hotel({
    required this.id,
    required this.destinationId,
    required this.destinationName,
    required this.name,
    required this.type,
    required this.pricePerNight,
    required this.amenities,
    required this.roomTypes,
    required this.imageUrl,
    required this.lat,
    required this.lng,
    required this.rating,
    required this.reviewsCount,
    required this.availableRooms,
    this.featured = false,
  });

  factory Hotel.fromMap(Map<String, dynamic> m) {
    return Hotel(
      id: (m['id'] ?? '').toString(),
      destinationId: (m['destination_id'] ?? '').toString(),
      destinationName: (m['destination_name'] ?? '').toString(),
      name: (m['name'] ?? '').toString(),
      type: (m['type'] ?? 'Mountain Resort').toString(),
      pricePerNight: (m['price_per_night'] as num?)?.toInt() ?? 0,
      amenities: (m['amenities'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      roomTypes: (m['room_types'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      imageUrl: (m['image_url'] ?? '').toString(),
      lat: (m['lat'] as num?)?.toDouble() ?? 35.4,
      lng: (m['lng'] as num?)?.toDouble() ?? 74.6,
      rating: (m['rating'] as num?)?.toDouble() ?? 4.9,
      reviewsCount: (m['reviews_count'] as num?)?.toInt() ?? 120,
      availableRooms: (m['available_rooms'] as num?)?.toInt() ?? 4,
      featured: m['featured'] as bool? ?? false,
    );
  }
}

class Vehicle {
  final String id;
  final String? destinationId;
  final String name;
  final String type;
  final String capacity;
  final String driverName;
  final bool driverIncluded;
  final int pricePerDay;
  final String terrainSuitability;
  final List<String> features;
  final String imageUrl;
  final double rating;
  final int tripsCompleted;

  const Vehicle({
    required this.id,
    this.destinationId,
    required this.name,
    required this.type,
    required this.capacity,
    required this.driverName,
    this.driverIncluded = true,
    required this.pricePerDay,
    required this.terrainSuitability,
    required this.features,
    required this.imageUrl,
    required this.rating,
    required this.tripsCompleted,
  });

  factory Vehicle.fromMap(Map<String, dynamic> m) {
    return Vehicle(
      id: (m['id'] ?? '').toString(),
      destinationId: m['destination_id']?.toString(),
      name: (m['name'] ?? '').toString(),
      type: (m['type'] ?? '4x4 SUV').toString(),
      capacity: (m['capacity'] ?? '4 Passengers').toString(),
      driverName: (m['driver_name'] ?? 'Licensed Mountain Chauffeur').toString(),
      driverIncluded: m['driver_included'] as bool? ?? true,
      pricePerDay: (m['price_per_day'] as num?)?.toInt() ?? 15000,
      terrainSuitability: (m['terrain_suitability'] ?? '').toString(),
      features: (m['features'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      imageUrl: (m['image_url'] ?? '').toString(),
      rating: (m['rating'] as num?)?.toDouble() ?? 4.9,
      tripsCompleted: (m['trips_completed'] as num?)?.toInt() ?? 200,
    );
  }
}

class RoadAlert {
  final String id;
  final String roadName;
  final String section;
  final String status; // open | restricted | closed
  final String statusLabel;
  final String weather;
  final String temperature;
  final String suitableVehicles;
  final String note;
  final double lat;
  final double lng;
  final DateTime updatedAt;

  const RoadAlert({
    required this.id,
    required this.roadName,
    required this.section,
    required this.status,
    required this.statusLabel,
    required this.weather,
    required this.temperature,
    required this.suitableVehicles,
    required this.note,
    required this.lat,
    required this.lng,
    required this.updatedAt,
  });

  factory RoadAlert.fromMap(Map<String, dynamic> m) {
    return RoadAlert(
      id: (m['id'] ?? '').toString(),
      roadName: (m['road_name'] ?? '').toString(),
      section: (m['section'] ?? '').toString(),
      status: (m['status'] ?? 'open').toString(),
      statusLabel: (m['status_label'] ?? 'OPEN').toString(),
      weather: (m['weather'] ?? 'Clear').toString(),
      temperature: (m['temperature'] ?? '15°C').toString(),
      suitableVehicles: (m['suitable_vehicles'] ?? 'All vehicles').toString(),
      note: (m['note'] ?? '').toString(),
      lat: (m['lat'] as num?)?.toDouble() ?? 35.9208,
      lng: (m['lng'] as num?)?.toDouble() ?? 74.3080,
      updatedAt: DateTime.tryParse((m['updated_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class BookingDraft {
  final String itemType; // tour | hotel | transport
  final String itemId;
  final String itemTitle;
  final String subtitle;
  final int unitPricePkr;
  final String unitLabel; // per person | per night | per day
  final int defaultDurationDays;

  const BookingDraft({
    required this.itemType,
    required this.itemId,
    required this.itemTitle,
    required this.subtitle,
    required this.unitPricePkr,
    required this.unitLabel,
    this.defaultDurationDays = 3,
  });

  /// Calculates total PKR cleanly and deterministically (unit-tested).
  static int calculateTotalPkr({
    required String itemType,
    required int unitPricePkr,
    required int guests,
    required int durationDays,
  }) {
    final safeGuests = guests < 1 ? 1 : guests;
    final safeDays = durationDays < 1 ? 1 : durationDays;

    switch (itemType) {
      case 'tour':
        return unitPricePkr * safeGuests;
      case 'hotel':
        final roomsNeeded = ((safeGuests + 1) ~/ 2).clamp(1, 10);
        return unitPricePkr * safeDays * roomsNeeded;
      case 'transport':
        return unitPricePkr * safeDays;
      default:
        return unitPricePkr * safeGuests;
    }
  }
}

class BookingRecord {
  final String id;
  final String? userId;
  final String itemType;
  final String itemId;
  final String itemTitle;
  final DateTime startDate;
  final DateTime endDate;
  final int guests;
  final String travelerName;
  final String travelerPhone;
  final String travelerEmail;
  final String travelerCnic;
  final String notes;
  final int totalPkr;
  final String paymentMethod; // jazzcash | easypaisa | raast | cash_on_arrival
  final String paymentStatus; // paid | pending
  final String paymentReference;
  final String status; // pending | confirmed | cancelled
  final DateTime createdAt;

  const BookingRecord({
    required this.id,
    this.userId,
    required this.itemType,
    required this.itemId,
    required this.itemTitle,
    required this.startDate,
    required this.endDate,
    required this.guests,
    required this.travelerName,
    required this.travelerPhone,
    required this.travelerEmail,
    required this.travelerCnic,
    required this.notes,
    required this.totalPkr,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.paymentReference,
    required this.status,
    required this.createdAt,
  });

  BookingRecord copyWith({
    String? status,
    String? paymentStatus,
  }) {
    return BookingRecord(
      id: id,
      userId: userId,
      itemType: itemType,
      itemId: itemId,
      itemTitle: itemTitle,
      startDate: startDate,
      endDate: endDate,
      guests: guests,
      travelerName: travelerName,
      travelerPhone: travelerPhone,
      travelerEmail: travelerEmail,
      travelerCnic: travelerCnic,
      notes: notes,
      totalPkr: totalPkr,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_type': itemType,
      'item_id': itemId,
      'item_title': itemTitle,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'guests': guests,
      'traveler_name': travelerName,
      'traveler_phone': travelerPhone,
      'traveler_email': travelerEmail,
      'traveler_cnic': travelerCnic,
      'notes': notes,
      'total_pkr': totalPkr,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
      'payment_reference': paymentReference,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory BookingRecord.fromJson(Map<String, dynamic> m) {
    return BookingRecord(
      id: (m['id'] ?? '').toString(),
      userId: m['user_id']?.toString(),
      itemType: (m['item_type'] ?? 'tour').toString(),
      itemId: (m['item_id'] ?? '').toString(),
      itemTitle: (m['item_title'] ?? '').toString(),
      startDate: DateTime.tryParse((m['start_date'] ?? '').toString()) ?? DateTime.now(),
      endDate: DateTime.tryParse((m['end_date'] ?? '').toString()) ?? DateTime.now(),
      guests: (m['guests'] as num?)?.toInt() ?? 2,
      travelerName: (m['traveler_name'] ?? '').toString(),
      travelerPhone: (m['traveler_phone'] ?? '').toString(),
      travelerEmail: (m['traveler_email'] ?? '').toString(),
      travelerCnic: (m['traveler_cnic'] ?? '').toString(),
      notes: (m['notes'] ?? '').toString(),
      totalPkr: (m['total_pkr'] as num?)?.toInt() ?? 0,
      paymentMethod: (m['payment_method'] ?? 'jazzcash').toString(),
      paymentStatus: (m['payment_status'] ?? 'paid').toString(),
      paymentReference: (m['payment_reference'] ?? '').toString(),
      status: (m['status'] ?? 'confirmed').toString(),
      createdAt: DateTime.tryParse((m['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
