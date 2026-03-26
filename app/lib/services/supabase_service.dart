import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/env_config.dart';

/// Supabase client singleton + auth + realtime helpers.
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase. Call once in main().
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      anonKey: EnvConfig.supabaseAnonKey,
    );
  }

  // ── Auth ──

  static User? get currentUser => client.auth.currentUser;
  static String? get userId => currentUser?.id;
  static bool get isLoggedIn => currentUser != null;

  /// Phone OTP login — step 1: send OTP
  static Future<void> sendOtp(String phone) async {
    await client.auth.signInWithOtp(phone: phone);
  }

  /// Phone OTP login — step 2: verify OTP
  static Future<AuthResponse> verifyOtp(String phone, String token) async {
    return await client.auth.verifyOTP(
      phone: phone,
      token: token,
      type: OtpType.sms,
    );
  }

  /// Sign out
  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  /// Google Sign-In
  static Future<AuthResponse> signInWithGoogle() async {
    final webClientId = EnvConfig.googleWebClientId;
    final iosClientId = EnvConfig.googleIosClientId;

    final googleSignIn = GoogleSignIn(
      serverClientId: webClientId.isNotEmpty ? webClientId : null,
      clientId: iosClientId.isNotEmpty ? iosClientId : null,
    );

    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) {
      throw 'Google sign in aborted';
    }

    final googleAuth = await googleUser.authentication;
    final accessToken = googleAuth.accessToken;
    final idToken = googleAuth.idToken;

    if (idToken == null) {
      throw 'No ID Token found.';
    }

    return await client.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  }

  // ── Shop ──

  /// Get current user's shop
  static Future<Map<String, dynamic>?> getCurrentShop() async {
    final uid = userId;
    if (uid == null) return null;

    final res = await client
        .from('shop_users')
        .select('shops(*)')
        .eq('user_id', uid)
        .limit(1)
        .maybeSingle();

    return res?['shops'] as Map<String, dynamic>?;
  }

  /// Create shop during onboarding
  static Future<Map<String, dynamic>> createShop({
    required String name,
    required String category,
    required String city,
  }) async {
    final uid = userId!;

    // Create shop
    final shop = await client.from('shops').insert({
      'owner_user_id': uid,
      'name': name,
      'category': category,
      'city': city,
      'onboarding_status': 'active',
    }).select().single();

    // Create shop_users link
    await client.from('shop_users').insert({
      'shop_id': shop['id'],
      'user_id': uid,
      'role': 'owner',
    });

    // Create wallet
    await client.from('wallet_accounts').insert({
      'shop_id': shop['id'],
      'balance_credits': 0,
    });

    return shop;
  }

  // ── Realtime ──

  /// Subscribe to thread updates for a shop
  static RealtimeChannel subscribeToThreads(
    String shopId,
    void Function(Map<String, dynamic>) onUpdate,
  ) {
    return client
        .channel('threads:$shopId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'threads',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'shop_id',
            value: shopId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }

  /// Subscribe to wallet balance changes
  static RealtimeChannel subscribeToWallet(
    String shopId,
    void Function(Map<String, dynamic>) onUpdate,
  ) {
    return client
        .channel('wallet:$shopId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'wallet_accounts',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'shop_id',
            value: shopId,
          ),
          callback: (payload) => onUpdate(payload.newRecord),
        )
        .subscribe();
  }
}
