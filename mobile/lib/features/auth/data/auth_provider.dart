import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase_client.dart';
import '../../../core/theme/theme_provider.dart';

class AppUser {
  final String id;
  final String email;
  final String fullName;
  final String phone;
  final bool isCloudAccount;

  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone = '',
    this.isCloudAccount = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'phone': phone,
        'isCloudAccount': isCloudAccount,
      };

  factory AppUser.fromJson(Map<String, dynamic> m) => AppUser(
        id: (m['id'] ?? '').toString(),
        email: (m['email'] ?? '').toString(),
        fullName: (m['fullName'] ?? 'Traveler').toString(),
        phone: (m['phone'] ?? '').toString(),
        isCloudAccount: m['isCloudAccount'] as bool? ?? false,
      );
}

class AuthViewState {
  final AppUser? user;
  final bool isLoading;
  final String? errorMessage;
  final String? infoMessage;
  final String? pendingVerificationEmail;

  const AuthViewState({
    this.user,
    this.isLoading = false,
    this.errorMessage,
    this.infoMessage,
    this.pendingVerificationEmail,
  });

  bool get isAuthenticated => user != null;

  AuthViewState copyWith({
    AppUser? user,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? infoMessage,
    bool clearInfo = false,
    String? pendingVerificationEmail,
    bool clearPendingEmail = false,
  }) {
    return AuthViewState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      infoMessage: clearInfo ? null : (infoMessage ?? this.infoMessage),
      pendingVerificationEmail: clearPendingEmail
          ? null
          : (pendingVerificationEmail ?? this.pendingVerificationEmail),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthViewState> {
  static const String _localSessionKey = 'safarnama_auth_user_v1';
  final SharedPreferences _prefs;

  AuthNotifier(this._prefs) : super(const AuthViewState()) {
    _restoreSession();
  }

  void _restoreSession() {
    final client = SupabaseService.clientOrNull;
    final sbUser = client?.auth.currentUser;
    if (sbUser != null) {
      state = AuthViewState(
        user: AppUser(
          id: sbUser.id,
          email: sbUser.email ?? '',
          fullName: (sbUser.userMetadata?['full_name'] ??
                  (sbUser.email?.split('@').first ?? 'Traveler'))
              .toString(),
          phone: (sbUser.userMetadata?['phone'] ?? '').toString(),
          isCloudAccount: true,
        ),
      );
      return;
    }

    final savedJson = _prefs.getString(_localSessionKey);
    if (savedJson != null && savedJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(savedJson) as Map<String, dynamic>;
        state = AuthViewState(user: AppUser.fromJson(decoded));
      } catch (_) {}
    }
  }

  void clearMessages() {
    state = state.copyWith(clearError: true, clearInfo: true);
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (!trimmedEmail.contains('@') || password.length < 6) {
      state = state.copyWith(
        errorMessage: 'Enter a valid email address and at least 6 characters for password.',
        clearInfo: true,
      );
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);

    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final res = await client.auth.signInWithPassword(
          email: trimmedEmail,
          password: password,
        );
        final sbUser = res.user;
        if (sbUser != null) {
          state = AuthViewState(
            user: AppUser(
              id: sbUser.id,
              email: sbUser.email ?? trimmedEmail,
              fullName: (sbUser.userMetadata?['full_name'] ??
                      trimmedEmail.split('@').first)
                  .toString(),
              phone: (sbUser.userMetadata?['phone'] ?? '').toString(),
              isCloudAccount: true,
            ),
          );
          return true;
        }
      } on AuthException catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.message);
        return false;
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Unable to sign in right now. Check your internet connection.',
        );
        return false;
      }
    }

    // Local session mode when Supabase .env placeholders are active
    final localUser = AppUser(
      id: 'local-${trimmedEmail.hashCode.abs()}',
      email: trimmedEmail,
      fullName: _formatNameFromEmail(trimmedEmail),
    );
    await _prefs.setString(_localSessionKey, jsonEncode(localUser.toJson()));
    state = AuthViewState(user: localUser);
    return true;
  }

  Future<bool> signUp({
    required String fullName,
    required String phone,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    final trimmedName = fullName.trim();
    if (trimmedName.length < 2) {
      state = state.copyWith(errorMessage: 'Please enter your full name.');
      return false;
    }
    if (!trimmedEmail.contains('@')) {
      state = state.copyWith(errorMessage: 'Please enter a valid email address.');
      return false;
    }
    if (password.length < 6) {
      state = state.copyWith(errorMessage: 'Password must be at least 6 characters.');
      return false;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);

    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        final res = await client.auth.signUp(
          email: trimmedEmail,
          password: password,
          data: {
            'full_name': trimmedName,
            'phone': phone.trim(),
          },
        );
        if (res.session == null) {
          state = state.copyWith(
            isLoading: false,
            pendingVerificationEmail: trimmedEmail,
            infoMessage: 'Verification link sent to $trimmedEmail.',
          );
          return false;
        }
        final sbUser = res.user!;
        state = AuthViewState(
          user: AppUser(
            id: sbUser.id,
            email: sbUser.email ?? trimmedEmail,
            fullName: trimmedName,
            phone: phone.trim(),
            isCloudAccount: true,
          ),
        );
        return true;
      } on AuthException catch (e) {
        state = state.copyWith(isLoading: false, errorMessage: e.message);
        return false;
      } catch (_) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Could not complete registration. Check your network.',
        );
        return false;
      }
    }

    final localUser = AppUser(
      id: 'local-${trimmedEmail.hashCode.abs()}',
      email: trimmedEmail,
      fullName: trimmedName,
      phone: phone.trim(),
    );
    await _prefs.setString(_localSessionKey, jsonEncode(localUser.toJson()));
    state = AuthViewState(user: localUser);
    return true;
  }

  Future<void> resendVerificationEmail() async {
    final email = state.pendingVerificationEmail;
    if (email == null || email.isEmpty) return;

    state = state.copyWith(isLoading: true, clearError: true);
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        await client.auth.resend(type: OtpType.signup, email: email);
        state = state.copyWith(
          isLoading: false,
          infoMessage: 'Verification email resent to $email.',
        );
        return;
      } catch (e) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to resend verification email.',
        );
        return;
      }
    }
    state = state.copyWith(
      isLoading: false,
      infoMessage: 'Verification email resent to $email.',
    );
  }

  Future<void> sendPasswordReset(String email) async {
    final trimmed = email.trim();
    if (!trimmed.contains('@')) {
      state = state.copyWith(errorMessage: 'Enter your account email first.');
      return;
    }

    state = state.copyWith(isLoading: true, clearError: true, clearInfo: true);
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        await client.auth.resetPasswordForEmail(trimmed);
      } catch (_) {}
    }
    state = state.copyWith(
      isLoading: false,
      infoMessage: 'If an account exists for $trimmed, password reset instructions have been sent.',
    );
  }

  Future<void> signOut() async {
    final client = SupabaseService.clientOrNull;
    if (client != null) {
      try {
        await client.auth.signOut();
      } catch (_) {}
    }
    await _prefs.remove(_localSessionKey);
    state = const AuthViewState();
  }

  void dismissVerificationView() {
    state = state.copyWith(clearPendingEmail: true, clearError: true, clearInfo: true);
  }

  String _formatNameFromEmail(String email) {
    final prefix = email.split('@').first.replaceAll('.', ' ').replaceAll('_', ' ');
    if (prefix.isEmpty) return 'Traveler';
    return prefix
        .split(' ')
        .where((p) => p.isNotEmpty)
        .map((p) => p[0].toUpperCase() + p.substring(1))
        .join(' ');
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthViewState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AuthNotifier(prefs);
});
