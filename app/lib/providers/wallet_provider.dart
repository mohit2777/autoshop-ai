import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/wallet_service.dart';
import 'auth_provider.dart';

/// Wallet state — balance, ledger, loading states.
class WalletState {
  final int balance;
  final List<Map<String, dynamic>> ledger;
  final bool isLoading;
  final String? error;

  const WalletState({
    this.balance = 0,
    this.ledger = const [],
    this.isLoading = false,
    this.error,
  });

  WalletState copyWith({
    int? balance,
    List<Map<String, dynamic>>? ledger,
    bool? isLoading,
    String? error,
  }) =>
      WalletState(
        balance: balance ?? this.balance,
        ledger: ledger ?? this.ledger,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class WalletNotifier extends Notifier<WalletState> {
  @override
  WalletState build() => const WalletState();

  String get _shopId => ref.read(authProvider).shopId;

  Future<void> load() async {
    if (_shopId.isEmpty) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final balance = await WalletService.getBalance(_shopId);
      final ledger = await WalletService.getLedger(_shopId);
      state = state.copyWith(balance: balance, ledger: ledger, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async => load();

  void updateBalance(int newBalance) {
    state = state.copyWith(balance: newBalance);
  }
}

final walletProvider = NotifierProvider<WalletNotifier, WalletState>(
  WalletNotifier.new,
);
