import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static bool _isConfigured = false;

  static bool get isConfigured => _isConfigured;

  static SupabaseClient? get clientOrNull {
    if (!_isConfigured) return null;
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('[SafarNama] .env not loaded, running in local catalogue mode: $e');
      _isConfigured = false;
      return;
    }

    final url = (dotenv.env['SUPABASE_URL'] ?? '').trim();
    final publishableKey =
        (dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ?? dotenv.env['SUPABASE_ANON_KEY'] ?? '').trim();

    final hasValidUrl = url.startsWith('https://') &&
        !url.contains('your-project-id') &&
        url.contains('.supabase.co');
    final hasValidKey = publishableKey.isNotEmpty &&
        !publishableKey.contains('your-supabase-publishable-key') &&
        !publishableKey.contains('your-supabase-anon-key') &&
        publishableKey.length > 24;

    if (!hasValidUrl || !hasValidKey) {
      debugPrint('[SafarNama] Placeholder Supabase keys detected — using local catalogue & mock auth.');
      _isConfigured = false;
      return;
    }

    try {
      await Supabase.initialize(
        url: url,
        publishableKey: publishableKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _isConfigured = true;
    } catch (e) {
      debugPrint('[SafarNama] Supabase initialization failed, falling back to local mode: $e');
      _isConfigured = false;
    }
  }
}
