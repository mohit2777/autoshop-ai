import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ai_service.dart';
import 'auth_provider.dart';

class StrategyMessage {
  final String sender; // 'owner', 'ai'
  final String text;
  final String time;
  final String? type; // null, 'suggestion', 'campaign_draft'
  final Map<String, dynamic>? data;

  StrategyMessage({
    required this.sender,
    required this.text,
    required this.time,
    this.type,
    this.data,
  });
}

class StrategyState {
  final List<StrategyMessage> messages;
  final bool isAiTyping;
  final String? error;

  const StrategyState({
    this.messages = const [],
    this.isAiTyping = false,
    this.error,
  });

  StrategyState copyWith({
    List<StrategyMessage>? messages,
    bool? isAiTyping,
    String? error,
  }) =>
      StrategyState(
        messages: messages ?? this.messages,
        isAiTyping: isAiTyping ?? this.isAiTyping,
        error: error,
      );
}

class StrategyNotifier extends Notifier<StrategyState> {
  @override
  StrategyState build() => const StrategyState();

  AuthState get _auth => ref.read(authProvider);

  /// Initialize with a greeting from AI
  void initialize() {
    final now = _timeString();
    state = StrategyState(messages: [
      StrategyMessage(
        sender: 'ai',
        text: 'Good ${_greeting()}, ${_auth.ownerName}! 🌤️ '
            'I\'m your AI assistant for ${_auth.shopName}. '
            'Tell me about any campaign ideas or just ask for suggestions!',
        time: now,
      ),
    ]);
  }

  /// Send a message from the owner and get AI response
  Future<void> sendMessage(String text) async {
    final now = _timeString();

    // Add owner message
    final updated = [
      ...state.messages,
      StrategyMessage(sender: 'owner', text: text, time: now),
    ];
    state = state.copyWith(messages: updated, isAiTyping: true);

    try {
      // Build conversation history for Gemini
      final history = state.messages.map((m) {
        return {
          'role': m.sender == 'owner' ? 'user' : 'assistant',
          'content': m.text,
        };
      }).toList();

      final systemPrompt = '''You are the AI business assistant for "${_auth.shopName}" (${_auth.shopCategory}) in ${_auth.shopCity}.
You help the shop owner create WhatsApp marketing campaigns and provide business suggestions.
Be concise, friendly, and action-oriented. Use simple language that a 40-55 year old Indian shop owner would understand.
If the owner describes a campaign idea, help refine it and suggest audience targeting.
If asked for suggestions, provide specific, data-driven recommendations.''';

      final response = await AiService.chatWithHistory(
        systemPrompt: systemPrompt,
        messages: history.cast<Map<String, String>>(),
      );

      state = state.copyWith(
        messages: [
          ...state.messages,
          StrategyMessage(sender: 'ai', text: response, time: _timeString()),
        ],
        isAiTyping: false,
      );
    } catch (e) {
      state = state.copyWith(
        isAiTyping: false,
        error: e.toString(),
        messages: [
          ...state.messages,
          StrategyMessage(
            sender: 'ai',
            text: 'Sorry, I had trouble connecting. Please try again.',
            time: _timeString(),
          ),
        ],
      );
    }
  }

  String _timeString() {
    final now = DateTime.now();
    final hour = now.hour > 12 ? now.hour - 12 : now.hour;
    final ampm = now.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${now.minute.toString().padLeft(2, '0')} $ampm';
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}

final strategyProvider =
    NotifierProvider<StrategyNotifier, StrategyState>(
  StrategyNotifier.new,
);
