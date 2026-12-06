import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/supabase_client.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/models/travel_models.dart';
import '../../auth/data/auth_provider.dart';

class BookingsNotifier extends StateNotifier<List<BookingRecord>> {
  final SharedPreferences _prefs;
  final Ref _ref;

  BookingsNotifier(this._prefs, this._ref) : super(const []) {
    _loadLocal();
    _syncCloudBookings();
  }

  void _loadLocal() {
    final raw = _prefs.getString(AppConstants.prefLocalBookings);
    if (raw == null || raw.isEmpty) return;
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => BookingRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (e) {
      debugPrint('[BookingsNotifier] failed to parse local bookings: $e');
    }
  }

  Future<void> _persistLocal(List<BookingRecord> items) async {
    final encoded = jsonEncode(items.map((b) => b.toJson()).toList());
    await _prefs.setString(AppConstants.prefLocalBookings, encoded);
  }

  Future<void> _syncCloudBookings() async {
    final client = SupabaseService.clientOrNull;
    final authUser = client?.auth.currentUser;
    if (client == null || authUser == null) return;

    try {
      final rows = await client
          .from('bookings')
          .select()
          .eq('user_id', authUser.id)
          .order('created_at', ascending: false);
      final cloudItems = rows.map((r) => BookingRecord.fromJson(r)).toList();
      if (cloudItems.isNotEmpty) {
        final merged = <String, BookingRecord>{
          for (final item in state) item.id: item,
          for (final item in cloudItems) item.id: item,
        };
        final sorted = merged.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        state = sorted;
        await _persistLocal(sorted);
      }
    } catch (e) {
      debugPrint('[BookingsNotifier] cloud sync skipped: $e');
    }
  }

  Future<BookingRecord> createBooking({
    required BookingDraft draft,
    required DateTime startDate,
    required DateTime endDate,
    required int guests,
    required String travelerName,
    required String travelerPhone,
    required String travelerEmail,
    required String travelerCnic,
    required String notes,
    required String paymentMethod,
  }) async {
    final durationDays = endDate.difference(startDate).inDays.clamp(1, 30);
    final totalPkr = BookingDraft.calculateTotalPkr(
      itemType: draft.itemType,
      unitPricePkr: draft.unitPricePkr,
      guests: guests,
      durationDays: durationDays,
    );

    final rng = Random();
    final bookingId = 'BK-PK-${10000 + rng.nextInt(89999)}';
    final prefix = switch (paymentMethod) {
      'jazzcash' => 'JC',
      'easypaisa' => 'EP',
      'raast' => 'RST',
      _ => 'COA',
    };
    final paymentRef = '$prefix-${100000 + rng.nextInt(899999)}';

    final isCashOnArrival = paymentMethod == 'cash_on_arrival';
    final authUser = _ref.read(authProvider).user;

    final record = BookingRecord(
      id: bookingId,
      userId: authUser?.id,
      itemType: draft.itemType,
      itemId: draft.itemId,
      itemTitle: draft.itemTitle,
      startDate: startDate,
      endDate: endDate,
      guests: guests,
      travelerName: travelerName.trim(),
      travelerPhone: travelerPhone.trim(),
      travelerEmail: travelerEmail.trim(),
      travelerCnic: travelerCnic.trim(),
      notes: notes.trim(),
      totalPkr: totalPkr,
      paymentMethod: paymentMethod,
      paymentStatus: isCashOnArrival ? 'pending' : 'paid',
      paymentReference: paymentRef,
      status: isCashOnArrival ? 'pending' : 'confirmed',
      createdAt: DateTime.now(),
    );

    final updated = [record, ...state];
    state = updated;
    await _persistLocal(updated);

    // Sync with Supabase if authenticated in cloud mode
    final client = SupabaseService.clientOrNull;
    final sbUser = client?.auth.currentUser;
    if (client != null && sbUser != null) {
      try {
        await client.from('bookings').insert({
          'id': record.id,
          'user_id': sbUser.id,
          'item_type': record.itemType,
          'item_id': record.itemId,
          'item_title': record.itemTitle,
          'start_date': record.startDate.toIso8601String().split('T').first,
          'end_date': record.endDate.toIso8601String().split('T').first,
          'guests': record.guests,
          'traveler_name': record.travelerName,
          'traveler_phone': record.travelerPhone,
          'traveler_email': record.travelerEmail,
          'traveler_cnic': record.travelerCnic,
          'notes': record.notes,
          'total_pkr': record.totalPkr,
          'payment_method': record.paymentMethod,
          'status': 'pending',
        });
        await client.from('payments').insert({
          'booking_id': record.id,
          'method': record.paymentMethod,
          'status': 'pending',
          'reference': record.paymentReference,
        });
      } catch (e) {
        debugPrint('[BookingsNotifier] cloud insert fallback kept locally: $e');
      }
    }

    return record;
  }

  Future<void> cancelBooking(String bookingId) async {
    final updated = [
      for (final b in state)
        if (b.id == bookingId)
          b.copyWith(status: 'cancelled')
        else
          b,
    ];
    state = updated;
    await _persistLocal(updated);

    final client = SupabaseService.clientOrNull;
    if (client != null && client.auth.currentUser != null) {
      try {
        await client
            .from('bookings')
            .update({'status': 'cancelled'})
            .eq('id', bookingId);
      } catch (e) {
        debugPrint('[BookingsNotifier] cloud cancel skipped: $e');
      }
    }
  }
}

final bookingsProvider =
    StateNotifierProvider<BookingsNotifier, List<BookingRecord>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return BookingsNotifier(prefs, ref);
});
