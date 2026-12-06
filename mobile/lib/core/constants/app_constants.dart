import 'package:latlong2/latlong.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'SafarNama';
  static const String appBadge = 'PK';
  static const String appTagline = 'Pakistan Domestic Travel Registry';
  static const String supportPhone = '(051) 111-SAFAR (72327)';
  static const String supportEmail = 'salam@safarnama.pk';
  static const String headOffice = 'Gwadar, Balochistan, Pakistan';

  // SharedPreferences storage keys
  static const String prefThemeMode = 'safarnama_theme_mode_v1';
  static const String prefLocalBookings = 'safarnama_local_bookings_v1';
  static const String prefSavedItems = 'safarnama_saved_items_v1';

  // Map defaults (Northern & Central Pakistan overview)
  static const LatLng pakistanCenter = LatLng(33.95, 73.35);
  static const LatLng northernCorridorCenter = LatLng(35.35, 74.35);
  static const String osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String osmUserAgentPackage = 'com.safarnama.safarnama_pk';
}
