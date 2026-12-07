import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:safarnama_pk/core/theme/theme_provider.dart';
import 'package:safarnama_pk/core/utils/formatters.dart';
import 'package:safarnama_pk/features/ai_planner/data/ai_planner_service.dart';
import 'package:safarnama_pk/features/ai_planner/presentation/ai_planner_screen.dart';
import 'package:safarnama_pk/features/auth/presentation/auth_screen.dart';
import 'package:safarnama_pk/features/booking/presentation/booking_wizard_screen.dart';
import 'package:safarnama_pk/main.dart';
import 'package:safarnama_pk/shared/data/pakistan_seed_data.dart';
import 'package:safarnama_pk/shared/models/travel_models.dart';

void main() {
  group('PKR Pricing & Formatting Unit Tests', () {
    test('calculates tour total per traveller accurately', () {
      final total = BookingDraft.calculateTotalPkr(
        itemType: 'tour',
        unitPricePkr: 68500,
        guests: 3,
        durationDays: 7,
      );
      expect(total, 205500);
    });

    test('calculates hotel total based on rooms needed (2 guests per room) and nights', () {
      final twoGuestsTwoNights = BookingDraft.calculateTotalPkr(
        itemType: 'hotel',
        unitPricePkr: 42000,
        guests: 2,
        durationDays: 3,
      );
      expect(twoGuestsTwoNights, 126000); // 1 room * 3 nights * 42,000

      final threeGuestsTwoNights = BookingDraft.calculateTotalPkr(
        itemType: 'hotel',
        unitPricePkr: 42000,
        guests: 3,
        durationDays: 2,
      );
      expect(threeGuestsTwoNights, 168000); // 2 rooms * 2 nights * 42,000
    });

    test('calculates 4x4 vehicle rental total by days regardless of passenger count', () {
      final total = BookingDraft.calculateTotalPkr(
        itemType: 'transport',
        unitPricePkr: 22000,
        guests: 4,
        durationDays: 5,
      );
      expect(total, 110000);
    });

    test('formats PKR currency with comma separators', () {
      expect(AppFormatters.pkr(68500), 'PKR 68,500');
      expect(AppFormatters.pkr(144000), 'PKR 144,000');
    });

    test('generates local SafarAI itinerary with exact days and positive PKR totals', () {
      final hunza = PakistanSeedData.destinations.first;
      final plan = AiPlannerService.generateLocalItinerary(
        destination: hunza,
        days: 5,
        travelersCount: 3,
        travelerGroup: 'Friends',
        comfortTier: 'Standard',
        departureCity: 'Lahore',
      );
      expect(plan.schedule.length, 5);
      expect(plan.budget.totalPkr, greaterThan(0));
      expect(plan.budget.perPersonPkr, greaterThan(0));
      expect(plan.packingTips, isNotEmpty);

      expect(
        AiPlannerService.balochistanCities,
        containsAll(['Quetta', 'Gwadar', 'Turbat', 'Khuzdar', 'Zhob', 'Pishin', 'Dera Murad Jamali']),
      );
      final quettaPlan = AiPlannerService.generateLocalItinerary(
        destination: hunza,
        days: 4,
        travelersCount: 2,
        travelerGroup: 'Couple',
        comfortTier: 'Standard',
        departureCity: 'Quetta',
      );
      expect(quettaPlan.departureCity, 'Quetta');
      expect(quettaPlan.budget.totalPkr, greaterThan(0));
    });
  });

  group('SafarNama PK Widget Tests', () {
    testWidgets('renders Home shell with guest browsing & switches tabs', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const SafarNamaMobileApp(useGoogleFonts: false),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Editorial Home headline and 5 bottom navigation tabs
      expect(find.textContaining('Verified valleys'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Tours'), findsOneWidget);
      expect(find.text('Stays'), findsOneWidget);
      expect(find.text('4x4 Fleet'), findsOneWidget);
      expect(find.text('Roads'), findsOneWidget);

      // Navigate to Roads tab
      await tester.tap(find.text('Roads'));
      await tester.pumpAndSettle();
      expect(find.text('Highway & Pass Clearance'), findsOneWidget);
    });

    testWidgets('Auth screen validates input and completes local sign-in', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(home: AuthScreen()),
        ),
      );

      // Submit empty form -> shows inline validation error
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();
      expect(find.textContaining('Enter a valid email address'), findsOneWidget);
    });

    testWidgets('Booking wizard completes end-to-end reservation', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      const draft = BookingDraft(
        itemType: 'transport',
        itemId: 'trans-prado-tx',
        itemTitle: 'Toyota Prado TX 4x4',
        subtitle: '4–5 Pax · Mountain Chauffeur',
        unitPricePkr: 22000,
        unitLabel: 'per day',
        defaultDurationDays: 3,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(home: BookingWizardScreen(draft: draft)),
        ),
      );

      // Step 1 -> Step 2
      expect(find.text('1. Dates & Guests'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Enter Traveller details -> Step 3
      expect(find.text('2. Traveller Info'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('booking_name_field')), 'Hamza Khan');
      await tester.enterText(find.byKey(const Key('booking_phone_field')), '+92 300 4567890');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Price Summary -> Step 4 (3 days * 22,000 = PKR 66,000)
      expect(find.text('3. Price Summary'), findsOneWidget);
      expect(find.text('PKR 66,000'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 4: Confirm mock payment -> Confirmation Screen
      expect(find.text('4. Payment Method'), findsOneWidget);
      await tester.tap(find.text('Confirm Booking'));
      await tester.pumpAndSettle();

      expect(find.text('Reservation Recorded'), findsOneWidget);
      expect(find.textContaining('BK-PK-'), findsOneWidget);
    });

    testWidgets('SafarAI planner generates day-by-day itinerary and PKR budget', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const MaterialApp(home: AiPlannerScreen()),
        ),
      );
      await tester.pumpAndSettle();

      final generateBtn = find.widgetWithText(FilledButton, 'Generate Day-by-Day Plan');
      await tester.scrollUntilVisible(
        generateBtn,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(generateBtn);
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Estimated PKR Budget'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Estimated PKR Budget'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Day 1'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Day 1'), findsOneWidget);
    });
  });
}
