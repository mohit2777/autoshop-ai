import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../core/mock_data.dart';

class ThreadScreen extends StatefulWidget {
  final String threadId;
  const ThreadScreen({super.key, required this.threadId});

  @override
  State<ThreadScreen> createState() => _ThreadScreenState();
}

class _ThreadScreenState extends State<ThreadScreen> {
  final _replyController = TextEditingController();
  final _scrollController = ScrollController();
  late List<Map<String, dynamic>> _messages;
  late Map<String, dynamic> _thread;

  @override
  void initState() {
    super.initState();
    _thread = MockData.threads.firstWhere(
      (t) => t['id'] == widget.threadId,
      orElse: () => MockData.threads.first,
    );
    _messages = List.from(MockData.threadMessages[widget.threadId] ?? []);
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendReply() {
    final text = _replyController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({
        'sender': 'owner',
        'text': text,
        'time': 'Now',
        'route': 'owner',
      });
    });
    _replyController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tags = (_thread['tags'] as List<dynamic>).cast<String>();
    final isEscalated = _thread['escalationStatus'] == 'pending_owner';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _thread['customerName'] as String,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Row(
              children: tags.take(2).map((tag) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  _formatTag(tag),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.oceanBlue,
                    fontSize: 11,
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Escalation Context Bar ──
          if (isEscalated && _thread['escalationReason'] != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.sunsetOrangeLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.sunsetOrange.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.sunsetOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _thread['escalationReason'] as String,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.sunsetOrange,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ── Messages ──
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final sender = msg['sender'] as String;

                if (sender == 'system') {
                  return _SystemMessage(text: msg['text'] as String);
                }

                return _ThreadBubble(
                  text: msg['text'] as String,
                  time: msg['time'] as String,
                  sender: sender,
                  route: msg['route'] as String?,
                );
              },
            ),
          ),

          // ── AI Suggestion Chips ──
          if (isEscalated)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _SuggestionChip(label: 'Share price', onTap: () {}),
                    _SuggestionChip(label: 'Check stock', onTap: () {}),
                    _SuggestionChip(label: 'Mark resolved', onTap: () {}),
                  ],
                ),
              ),
            ),

          // ── Composer ──
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2)),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _replyController,
                        decoration: InputDecoration(
                          hintText: 'Type a reply...',
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          suffixIcon: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.mic_rounded, color: AppColors.sunsetOrange),
                          ),
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendReply(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.oceanBlue,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: _sendReply,
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTag(String tag) {
    switch (tag) {
      case 'warm_lead': return 'Warm Lead';
      case 'campaign_reply': return 'Campaign Reply';
      case 'recent_buyer': return 'Recent Buyer';
      case 'qr_lead': return 'QR Lead';
      default: return tag;
    }
  }
}

class _ThreadBubble extends StatelessWidget {
  final String text;
  final String time;
  final String sender;
  final String? route;

  const _ThreadBubble({
    required this.text,
    required this.time,
    required this.sender,
    this.route,
  });

  @override
  Widget build(BuildContext context) {
    final isCustomer = sender == 'customer';
    final isAi = sender == 'ai';
    final isOwner = sender == 'owner';

    Color bgColor;
    if (isOwner) {
      bgColor = AppColors.oceanBlue;
    } else if (isCustomer) {
      bgColor = AppColors.cardSurface;
    } else {
      bgColor = const Color(0xFFF0FFF4); // Light green for AI
    }

    return Align(
      alignment: isCustomer ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.78),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isCustomer ? 4 : 18),
            bottomRight: Radius.circular(isCustomer ? 18 : 4),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 4, offset: const Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isAi)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: route == 'rag' ? AppColors.oceanBlue : AppColors.emeraldGreen,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      route == 'rag' ? 'AI (Detailed)' : 'AI',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: route == 'rag' ? AppColors.oceanBlue : AppColors.emeraldGreen,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            if (isOwner)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'You',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: isOwner ? Colors.white : AppColors.textPrimary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                time,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isOwner ? Colors.white60 : AppColors.textSecondary,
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

class _SystemMessage extends StatelessWidget {
  final String text;
  const _SystemMessage({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sunsetOrangeLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.sunsetOrange,
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SuggestionChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.oceanBlueLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.oceanBlue.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.oceanBlue,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
