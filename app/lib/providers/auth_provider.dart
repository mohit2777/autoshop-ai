import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';

/// Auth state — current user and shop info.
class AuthState {
  final bool isLoggedIn;
  final String? userId;
  final Map<String, dynamic>? shop;
  final bool isLoading;

  const AuthState({
    this.isLoggedIn = false,
    this.userId,
    this.shop,
    this.isLoading = false,
  });

  AuthState copyWith({
    bool? isLoggedIn,
    String? userId,
    Map<String, dynamic>? shop,
    bool? isLoading,
  }) =>
      AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        userId: userId ?? this.userId,
        shop: shop ?? this.shop,
        isLoading: isLoading ?? this.isLoading,
      );

  String get shopId => shop?['id'] ?? '';
  String get shopName => shop?['name'] ?? 'My Shop';
  String get ownerName => shop?['owner_name'] ?? 'Owner';
  String get shopCategory => shop?['category'] ?? '';
  String get shopCity => shop?['city'] ?? '';
  String get virtualNumber => shop?['virtual_whatsapp_number'] ?? '';
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  /// Check if user is already logged in
  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);

    if (SupabaseService.isLoggedIn) {
      final shop = await SupabaseService.getCurrentShop();
      state = AuthState(
        isLoggedIn: true,
        userId: SupabaseService.userId,
        shop: shop,
        isLoading: false,
      );
    } else {
      state = const AuthState(isLoading: false);
    }
  }

  /// Login with OTP
  Future<void> verifyOtp(String phone, String token) async {
    state = state.copyWith(isLoading: true);
    await SupabaseService.verifyOtp(phone, token);
    final shop = await SupabaseService.getCurrentShop();
    state = AuthState(
      isLoggedIn: true,
      userId: SupabaseService.userId,
      shop: shop,
      isLoading: false,
    );
  }

  /// Login with Google
  Future<void> loginWithGoogle() async {
    state = state.copyWith(isLoading: true);
    try {
      await SupabaseService.signInWithGoogle();
      final shop = await SupabaseService.getCurrentShop();
      state = AuthState(
        isLoggedIn: true,
        userId: SupabaseService.userId,
        shop: shop,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  /// Set shop after onboarding
  void setShop(Map<String, dynamic> shop) {
    state = state.copyWith(shop: shop);
  }

  /// Logout
  Future<void> logout() async {
    await SupabaseService.signOut();
    state = const AuthState();
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);
