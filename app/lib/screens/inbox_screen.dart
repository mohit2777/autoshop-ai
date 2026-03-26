import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../core/mock_data.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final escalated = MockData.threads.where((t) => t['escalationStatus'] == 'pending_owner').toList();
    final regular = MockData.threads.where((t) => t['escalationStatus'] != 'pending_owner').toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Inbox', style: Theme.of(context).textTheme.headlineMedium),
                  IconButton(
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  // ── Escalated Section ──
                  if (escalated.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.criticalRed),
                        const SizedBox(width: 6),
                        Text(
                          'Needs Your Attention',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.criticalRed,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...escalated.map((t) => _ThreadRow(thread: t, isEscalated: true)),
                    const SizedBox(height: 20),
                  ],

                  // ── Regular Threads ──
                  Text('All Conversations', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  ...regular.map((t) => _ThreadRow(thread: t, isEscalated: false)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreadRow extends StatelessWidget {
  final Map<String, dynamic> thread;
  final bool isEscalated;
  const _ThreadRow({required this.thread, required this.isEscalated});

  @override
  Widget build(BuildContext context) {
    final isUnread = thread['isUnread'] as bool;
    final tags = (thread['tags'] as List<dynamic>).cast<String>();

    return GestureDetector(
      onTap: () => context.push('/thread/${thread['id']}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(14),
          border: isEscalated
              ? Border.all(color: AppColors.criticalRed.withOpacity(0.25))
              : null,
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: isEscalated
                      ? AppColors.criticalRedLight
                      : AppColors.oceanBlueLight,
                  child: Text(
                    (thread['customerName'] as String)[0],
                    style: TextStyle(
                      color: isEscalated ? AppColors.criticalRed : AppColors.oceanBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (isUnread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.cardSurface, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          thread['customerName'] as String,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: isUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        thread['lastMessageAt'] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isUnread ? AppColors.oceanBlue : AppColors.textSecondary,
                          fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    thread['lastMessage'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: isUnread ? FontWeight.w500 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: tags.take(2).map((tag) => _TagChip(label: _formatTag(tag))).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTag(String tag) {
    switch (tag) {
      case 'warm_lead': return 'Warm Lead';
      case 'campaign_reply': return 'Campaign Reply';
      case 'recent_buyer': return 'Recent Buyer';
      case 'qr_lead': return 'QR Lead';
      case 'opted_out': return 'Opted Out';
      default: return tag;
    }
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.oceanBlueLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.oceanBlue,
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
      ),
    );
  }
}
