import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/campaign_service.dart';
import 'auth_provider.dart';

class CampaignsState {
  final List<Map<String, dynamic>> campaigns;
  final bool isLoading;
  final String? error;

  const CampaignsState({
    this.campaigns = const [],
    this.isLoading = false,
    this.error,
  });

  CampaignsState copyWith({
    List<Map<String, dynamic>>? campaigns,
    bool? isLoading,
    String? error,
  }) =>
      CampaignsState(
        campaigns: campaigns ?? this.campaigns,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class CampaignsNotifier extends Notifier<CampaignsState> {
  @override
  CampaignsState build() => const CampaignsState();

  String get _shopId => ref.read(authProvider).shopId;

  Future<void> load() async {
    if (_shopId.isEmpty) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final campaigns = await CampaignService.getCampaigns(_shopId);
      state = state.copyWith(campaigns: campaigns, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<Map<String, dynamic>> createDraft({
    required String title,
    required String objective,
    required String caption,
    String? mediaUrl,
    required int audienceCount,
    required int estimatedCredits,
  }) async {
    final draft = await CampaignService.createDraft(
      shopId: _shopId,
      title: title,
      objective: objective,
      caption: caption,
      mediaUrl: mediaUrl,
      audienceCount: audienceCount,
      estimatedCredits: estimatedCredits,
    );
    await load();
    return draft;
  }

  Future<void> approve(String campaignId, int credits) async {
    await CampaignService.approveCampaign(campaignId, confirmedCredits: credits);
    await load();
  }
}

final campaignsProvider =
    NotifierProvider<CampaignsNotifier, CampaignsState>(
  CampaignsNotifier.new,
);
