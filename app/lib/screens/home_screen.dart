import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../core/mock_data.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getGreeting(),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        MockData.ownerName,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.oceanBlueLight,
                      child: Text(
                        MockData.ownerName[0],
                        style: const TextStyle(
                          color: AppColors.oceanBlue,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Wallet Card ──
              _WalletCard(balance: MockData.walletBalance),

              const SizedBox(height: 16),

              // ── AI Suggestion Card ──
              _AiSuggestionCard(
                suggestion: MockData.currentSuggestion,
                onTap: () => context.go('/strategy'),
              ),

              const SizedBox(height: 20),

              // ── Active Campaigns ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Campaigns', style: Theme.of(context).textTheme.titleLarge),
                  TextButton(
                    onPressed: () {},
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...MockData.campaigns.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CampaignCard(
                  campaign: c,
                  onTap: () => context.go('/campaign-preview/${c['id']}'),
                ),
              )),

              const SizedBox(height: 12),

              // ── Escalation Alert ──
              ...MockData.threads
                  .where((t) => t['escalationStatus'] == 'pending_owner')
                  .take(1)
                  .map((t) => _EscalationCard(
                    thread: t,
                    onTap: () => context.go('/thread/${t['id']}'),
                  )),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => context.go('/strategy'),
        backgroundColor: AppColors.sunsetOrange,
        elevation: 8,
        child: const Icon(Icons.mic_rounded, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }
}

// ── Wallet Card ──
class _WalletCard extends StatelessWidget {
  final int balance;
  const _WalletCard({required this.balance});

  @override
  Widget build(BuildContext context) {
    final fillPercent = (balance / 2200).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          // Battery meter
          Container(
            width: 40,
            height: 72,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.oceanBlue, width: 2.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: FractionallySizedBox(
                      heightFactor: fillPercent,
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: fillPercent > 0.3 ? AppColors.oceanBlue : AppColors.criticalRed,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Wallet Balance', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 2),
                Text(
                  '$balance Credits',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => context.go('/wallet'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text('Recharge'),
          ),
        ],
      ),
    );
  }
}

// ── AI Suggestion Card ──
class _AiSuggestionCard extends StatelessWidget {
  final Map<String, dynamic> suggestion;
  final VoidCallback onTap;
  const _AiSuggestionCard({required this.suggestion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.emeraldGreen.withOpacity(0.3), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldGreenLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: AppColors.emeraldGreen, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'AI Suggestion',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.emeraldGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              suggestion['title'] as String,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              suggestion['description'] as String,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(icon: Icons.people_outline, label: suggestion['audience'] as String),
                const SizedBox(width: 8),
                _InfoChip(icon: Icons.toll_rounded, label: '~${suggestion['estimatedCredits']} credits'),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emeraldGreen,
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text(suggestion['cta'] as String),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ── Campaign Card ──
class _CampaignCard extends StatelessWidget {
  final Map<String, dynamic> campaign;
  final VoidCallback onTap;
  const _CampaignCard({required this.campaign, required this.onTap});

  Color _stateColor(String state) {
    switch (state) {
      case 'completed': return AppColors.emeraldGreen;
      case 'dispatching': return AppColors.oceanBlue;
      case 'pending_approval': return AppColors.sunsetOrange;
      case 'failed': return AppColors.criticalRed;
      default: return AppColors.textSecondary;
    }
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'completed': return 'Completed';
      case 'dispatching': return 'Sending...';
      case 'pending_approval': return 'Pending Approval';
      case 'draft': return 'Draft';
      case 'failed': return 'Failed';
      default: return state;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = campaign['state'] as String;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: _stateColor(state).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.campaign_rounded, color: _stateColor(state), size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campaign['title'] as String,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${campaign['audienceCount']} people',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Text('•', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: 8),
                      Text(
                        campaign['createdAt'] as String,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _stateColor(state).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _stateLabel(state),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _stateColor(state),
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Escalation Alert Card ──
class _EscalationCard extends StatelessWidget {
  final Map<String, dynamic> thread;
  final VoidCallback onTap;
  const _EscalationCard({required this.thread, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.criticalRed.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.criticalRedLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.priority_high_rounded, color: AppColors.criticalRed, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${thread['customerName']} needs your help',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.criticalRed,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    thread['lastMessage'] as String,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
