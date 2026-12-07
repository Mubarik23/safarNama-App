import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/ai_planner/presentation/ai_planner_screen.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/booking/presentation/booking_wizard_screen.dart';
import '../../features/booking/presentation/my_bookings_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/hotels/presentation/hotel_detail_screen.dart';
import '../../features/hotels/presentation/hotels_screen.dart';
import '../../features/map/presentation/pakistan_map_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/road_status/presentation/road_status_screen.dart';
import '../../features/tours/presentation/tour_detail_screen.dart';
import '../../features/tours/presentation/tours_screen.dart';
import '../../features/transport/presentation/transport_screen.dart';
import '../../shared/models/travel_models.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return SafarAppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tours',
                builder: (context, state) => const ToursScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/hotels',
                builder: (context, state) => const HotelsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transport',
                builder: (context, state) => const TransportScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/roads',
                builder: (context, state) => const RoadStatusScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/tours/:id',
        builder: (context, state) => TourDetailScreen(
          tourId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/hotels/:id',
        builder: (context, state) => HotelDetailScreen(
          hotelId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/map',
        builder: (context, state) => const PakistanMapScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/booking/new',
        builder: (context, state) {
          final draft = state.extra is BookingDraft
              ? state.extra as BookingDraft
              : const BookingDraft(
                  itemType: 'tour',
                  itemId: 'tour-hunza-expedition-7d',
                  itemTitle: '7-Day Hunza Valley, Attabad & Khunjerab Pass Expedition',
                  subtitle: '7D/6N · Hunza Valley & Passu',
                  unitPricePkr: 68500,
                  unitLabel: 'per traveller',
                  defaultDurationDays: 7,
                );
          return BookingWizardScreen(draft: draft);
        },
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/bookings',
        builder: (context, state) => const MyBookingsScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/ai-planner',
        builder: (context, state) => const AiPlannerScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});
