import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/customer_service.dart';
import 'auth_provider.dart';

class CustomersState {
  final List<Map<String, dynamic>> customers;
  final int totalCount;
  final String activeFilter;
  final String searchQuery;
  final bool isLoading;
  final String? error;

  const CustomersState({
    this.customers = const [],
    this.totalCount = 0,
    this.activeFilter = 'All',
    this.searchQuery = '',
    this.isLoading = false,
    this.error,
  });

  CustomersState copyWith({
    List<Map<String, dynamic>>? customers,
    int? totalCount,
    String? activeFilter,
    String? searchQuery,
    bool? isLoading,
    String? error,
  }) =>
      CustomersState(
        customers: customers ?? this.customers,
        totalCount: totalCount ?? this.totalCount,
        activeFilter: activeFilter ?? this.activeFilter,
        searchQuery: searchQuery ?? this.searchQuery,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class CustomersNotifier extends Notifier<CustomersState> {
  @override
  CustomersState build() => const CustomersState();

  String get _shopId => ref.read(authProvider).shopId;

  static const _filterToTag = {
    'Recent Buyers': 'recent_buyer',
    'Warm Leads': 'warm_lead',
    'Campaign Replies': 'campaign_responder',
    'Inactive': 'inactive',
    'Opted Out': null, // handled differently
  };

  Future<void> load() async {
    if (_shopId.isEmpty) return;
    state = state.copyWith(isLoading: true, error: null);
    try {
      final tagKey = _filterToTag[state.activeFilter];
      final customers = await CustomerService.getCustomers(
        _shopId,
        tagFilter: tagKey,
        searchQuery: state.searchQuery.isNotEmpty ? state.searchQuery : null,
      );
      final total = await CustomerService.totalCount(_shopId);
      state = state.copyWith(customers: customers, totalCount: total, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void setFilter(String filter) {
    state = state.copyWith(activeFilter: filter);
    load();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    load();
  }

  Future<int> syncContacts(List<Map<String, String>> contacts) async {
    final count = await CustomerService.syncContacts(_shopId, contacts);
    await load();
    return count;
  }
}

final customersProvider =
    NotifierProvider<CustomersNotifier, CustomersState>(
  CustomersNotifier.new,
);
