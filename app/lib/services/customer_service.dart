import 'supabase_service.dart';

/// Customer CRUD — contact sync, tagging, opt-out, search.
class CustomerService {
  static final _db = SupabaseService.client;

  /// List all customers for a shop with optional filters
  static Future<List<Map<String, dynamic>>> getCustomers(
    String shopId, {
    String? tagFilter,
    String? searchQuery,
    int limit = 50,
    int offset = 0,
  }) async {
    var query = _db
        .from('customers')
        .select('*, customer_tags(*)')
        .eq('shop_id', shopId);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.or('display_name.ilike.%$searchQuery%,phone_number.ilike.%$searchQuery%');
    }

    final res = await query
        .order('last_interaction_at', ascending: false)
        .range(offset, offset + limit - 1);

    var customers = List<Map<String, dynamic>>.from(res);

    // Client-side tag filter (since tags are in a related table)
    if (tagFilter != null && tagFilter.isNotEmpty) {
      customers = customers.where((c) {
        final tags = (c['customer_tags'] as List?) ?? [];
        return tags.any((t) => t['tag_key'] == tagFilter);
      }).toList();
    }

    return customers;
  }

  /// Get a single customer with full details
  static Future<Map<String, dynamic>> getCustomer(String customerId) async {
    return await _db
        .from('customers')
        .select('*, customer_tags(*)')
        .eq('id', customerId)
        .single();
  }

  /// Upsert contacts from device sync (bulk import)
  static Future<int> syncContacts(
    String shopId,
    List<Map<String, String>> contacts,
  ) async {
    int imported = 0;

    for (final contact in contacts) {
      final phone = contact['phone']!;
      final name = contact['name'] ?? phone;

      // Upsert — insert if new, skip if exists
      await _db.from('customers').upsert(
        {
          'shop_id': shopId,
          'phone_number': phone,
          'display_name': name,
          'source': 'device_sync',
          'is_opted_out': false,
          'last_interaction_at': DateTime.now().toIso8601String(),
        },
        onConflict: 'shop_id,phone_number',
      );
      imported++;
    }

    return imported;
  }

  /// Update customer opt-out status
  static Future<void> setOptOut(String customerId, bool optedOut) async {
    await _db.from('customers').update({
      'is_opted_out': optedOut,
    }).eq('id', customerId);
  }

  /// Add a tag to a customer
  static Future<void> addTag(
    String customerId,
    String tagKey, {
    String source = 'manual',
    double confidence = 1.0,
  }) async {
    await _db.from('customer_tags').upsert(
      {
        'customer_id': customerId,
        'tag_key': tagKey,
        'source': source,
        'confidence': confidence,
        'updated_at': DateTime.now().toIso8601String(),
      },
      onConflict: 'customer_id,tag_key',
    );
  }

  /// Remove a tag from a customer
  static Future<void> removeTag(String customerId, String tagKey) async {
    await _db
        .from('customer_tags')
        .delete()
        .eq('customer_id', customerId)
        .eq('tag_key', tagKey);
  }

  /// Get customer count by tag for campaign audience building
  static Future<int> countByTag(String shopId, String tagKey) async {
    final res = await _db
        .from('customers')
        .select('id, customer_tags!inner(tag_key)')
        .eq('shop_id', shopId)
        .eq('customer_tags.tag_key', tagKey)
        .eq('is_opted_out', false);

    return (res as List).length;
  }

  /// Get total customer count for a shop
  static Future<int> totalCount(String shopId) async {
    final res = await _db
        .from('customers')
        .select('id')
        .eq('shop_id', shopId);

    return (res as List).length;
  }
}
