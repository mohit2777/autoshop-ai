import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/supabase_service.dart';
import 'auth_provider.dart';

class ThreadsState {
  final List<Map<String, dynamic>> threads;
  final bool isLoading;
  final String? error;

  const ThreadsState({
    this.threads = const [],
    this.isLoading = false,
    this.error,
  });

  ThreadsState copyWith({
    List<Map<String, dynamic>>? threads,
    bool? isLoading,
    String? error,
  }) =>
      ThreadsState(
        threads: threads ?? this.threads,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );

  List<Map<String, dynamic>> get escalated =>
      threads.where((t) => t['escalation_status'] == 'pending_owner').toList();

  List<Map<String, dynamic>> get regular =>
      threads.where((t) => t['escalation_status'] != 'pending_owner').toList();

  int get unreadCount => threads.where((t) {
        final msgs = t['messages'] as List?;
        return msgs != null && msgs.isNotEmpty;
      }).length;
}

class ThreadsNotifier extends Notifier<ThreadsState> {
  @override
  ThreadsState build() => const ThreadsState();

  String get _shopId => ref.read(authProvider).shopId;

  Future<void> load() async {
    if (_shopId.isEmpty) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final res = await SupabaseService.client
          .from('threads')
          .select('*, customers(display_name, phone_number)')
          .eq('shop_id', _shopId)
          .order('last_message_at', ascending: false);

      state = state.copyWith(
        threads: List<Map<String, dynamic>>.from(res),
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Get messages for a specific thread
  Future<List<Map<String, dynamic>>> getMessages(String threadId) async {
    final res = await SupabaseService.client
        .from('messages')
        .select()
        .eq('thread_id', threadId)
        .order('created_at');

    return List<Map<String, dynamic>>.from(res);
  }

  /// Send owner reply to a thread
  Future<void> sendReply(String threadId, String text) async {
    await SupabaseService.client.from('messages').insert({
      'thread_id': threadId,
      'direction': 'outbound',
      'body': text,
      'route_type': 'owner',
      'confidence': 1.0,
    });

    // Update thread timestamp
    await SupabaseService.client.from('threads').update({
      'last_message_at': DateTime.now().toIso8601String(),
      'escalation_status': 'resolved',
    }).eq('id', threadId);

    await load();
  }
}

final threadsProvider = NotifierProvider<ThreadsNotifier, ThreadsState>(
  ThreadsNotifier.new,
);
