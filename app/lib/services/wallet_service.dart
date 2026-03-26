import 'supabase_service.dart';

/// Wallet service — balance, ledger, credit operations via Supabase.
class WalletService {
  static final _db = SupabaseService.client;

  /// Get current wallet balance for a shop
  static Future<int> getBalance(String shopId) async {
    final res = await _db
        .from('wallet_accounts')
        .select('balance_credits')
        .eq('shop_id', shopId)
        .single();
    return res['balance_credits'] as int;
  }

  /// Get wallet account details
  static Future<Map<String, dynamic>> getWalletAccount(String shopId) async {
    return await _db
        .from('wallet_accounts')
        .select()
        .eq('shop_id', shopId)
        .single();
  }

  /// Get ledger entries (recent transactions)
  static Future<List<Map<String, dynamic>>> getLedger(
    String shopId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final walletAccount = await getWalletAccount(shopId);
    final walletId = walletAccount['id'];

    final res = await _db
        .from('wallet_ledger_entries')
        .select()
        .eq('wallet_account_id', walletId)
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return List<Map<String, dynamic>>.from(res);
  }

  /// Check if shop can afford a given credit cost
  static Future<bool> canAfford(String shopId, int creditCost) async {
    final balance = await getBalance(shopId);
    return balance >= creditCost;
  }

  /// Deduct credits (called server-side via Edge Function for security)
  static Future<Map<String, dynamic>> deductCredits({
    required String shopId,
    required int credits,
    required String reasonCode,
    String? relatedEntityId,
  }) async {
    final response = await SupabaseService.client.functions.invoke(
      'deduct-credits',
      body: {
        'shop_id': shopId,
        'credits': credits,
        'reason_code': reasonCode,
        'related_entity_id': relatedEntityId,
      },
    );

    if (response.status != 200) {
      throw WalletServiceException('Credit deduction failed');
    }

    return response.data as Map<String, dynamic>;
  }
}

class WalletServiceException implements Exception {
  final String message;
  WalletServiceException(this.message);

  @override
  String toString() => 'WalletServiceException: $message';
}
