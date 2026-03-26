import 'supabase_service.dart';

/// Campaign lifecycle management — draft, approve, dispatch status, results.
class CampaignService {
  static final _db = SupabaseService.client;

  /// List campaigns for a shop
  static Future<List<Map<String, dynamic>>> getCampaigns(
    String shopId, {
    String? stateFilter,
    int limit = 20,
    int offset = 0,
  }) async {
    var query = _db.from('campaigns').select().eq('shop_id', shopId);

    if (stateFilter != null) {
      query = query.eq('state', stateFilter);
    }

    final res = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return List<Map<String, dynamic>>.from(res);
  }

  /// Get single campaign with audience stats
  static Future<Map<String, dynamic>> getCampaign(String campaignId) async {
    return await _db
        .from('campaigns')
        .select('*, campaign_audience_members(count)')
        .eq('id', campaignId)
        .single();
  }

  /// Create a campaign draft
  static Future<Map<String, dynamic>> createDraft({
    required String shopId,
    required String title,
    required String objective,
    required String caption,
    String? mediaUrl,
    required int audienceCount,
    required int estimatedCredits,
  }) async {
    return await _db.from('campaigns').insert({
      'shop_id': shopId,
      'title': title,
      'campaign_objective': objective,
      'preview_caption': caption,
      'preview_media_url': mediaUrl,
      'audience_snapshot_count': audienceCount,
      'estimated_credits': estimatedCredits,
      'state': 'draft',
      'created_by_user_id': SupabaseService.userId,
    }).select().single();
  }

  /// Approve a campaign — calls Edge Function for server-side validation
  static Future<Map<String, dynamic>> approveCampaign(
    String campaignId, {
    required int confirmedCredits,
  }) async {
    final response = await SupabaseService.client.functions.invoke(
      'campaign-approve',
      body: {
        'campaign_id': campaignId,
        'confirm_estimated_credits': confirmedCredits,
      },
    );

    if (response.status != 200) {
      throw CampaignServiceException('Campaign approval failed');
    }

    return response.data as Map<String, dynamic>;
  }

  /// Cancel a campaign
  static Future<void> cancelCampaign(String campaignId) async {
    await _db.from('campaigns').update({
      'state': 'cancelled',
    }).eq('id', campaignId);
  }

  /// Get campaign results (replies, engagement)
  static Future<Map<String, dynamic>> getCampaignResults(
    String campaignId,
  ) async {
    final campaign = await getCampaign(campaignId);

    // Count replies from threads associated with this campaign
    final audienceMembers = await _db
        .from('campaign_audience_members')
        .select('dispatch_status')
        .eq('campaign_id', campaignId);

    final sent = (audienceMembers as List)
        .where((m) => m['dispatch_status'] == 'sent')
        .length;
    final failed = (audienceMembers)
        .where((m) => m['dispatch_status'] == 'failed')
        .length;

    return {
      ...campaign,
      'sent_count': sent,
      'failed_count': failed,
      'total_audience': audienceMembers.length,
    };
  }

  /// Get campaign audience members for a campaign
  static Future<List<Map<String, dynamic>>> getAudienceMembers(
    String campaignId, {
    String? statusFilter,
  }) async {
    var query = _db
        .from('campaign_audience_members')
        .select('*, customers(display_name, phone_number)')
        .eq('campaign_id', campaignId);

    if (statusFilter != null) {
      query = query.eq('dispatch_status', statusFilter);
    }

    return List<Map<String, dynamic>>.from(await query);
  }
}

class CampaignServiceException implements Exception {
  final String message;
  CampaignServiceException(this.message);

  @override
  String toString() => 'CampaignServiceException: $message';
}
