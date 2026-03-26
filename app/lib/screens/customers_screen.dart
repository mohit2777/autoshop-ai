import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/mock_data.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  String _selectedFilter = 'All';
  final _searchController = TextEditingController();
  String _searchQuery = '';

  final _filters = ['All', 'Recent Buyers', 'Warm Leads', 'Campaign Replies', 'Inactive', 'Opted Out'];

  List<Map<String, dynamic>> get _filteredCustomers {
    var customers = MockData.customers;

    // Apply search
    if (_searchQuery.isNotEmpty) {
      customers = customers.where((c) {
        final name = (c['name'] as String).toLowerCase();
        final phone = (c['phone'] as String).toLowerCase();
        return name.contains(_searchQuery.toLowerCase()) || phone.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply filter
    switch (_selectedFilter) {
      case 'Recent Buyers':
        return customers.where((c) => (c['tags'] as List).contains('recent_buyer')).toList();
      case 'Warm Leads':
        return customers.where((c) => (c['tags'] as List).contains('warm_lead')).toList();
      case 'Campaign Replies':
        return customers.where((c) => (c['tags'] as List).contains('campaign_responder')).toList();
      case 'Inactive':
        return customers.where((c) => (c['tags'] as List).contains('inactive')).toList();
      case 'Opted Out':
        return customers.where((c) => c['isOptedOut'] == true).toList();
      default:
        return customers;
    }
  }

  @override
  Widget build(BuildContext context) {
    final customers = _filteredCustomers;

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
                  Text('Customers', style: Theme.of(context).textTheme.headlineMedium),
                  Text(
                    '${MockData.customers.length} total',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Search ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: InputDecoration(
                  hintText: 'Search customers...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Filter Chips ──
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = filter == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedFilter = filter),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.oceanBlue : AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.oceanBlue : AppColors.border,
                          ),
                        ),
                        child: Text(
                          filter,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // ── Customer List ──
            Expanded(
              child: customers.isEmpty
                  ? _EmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: customers.length,
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        return _CustomerCard(customer: customer);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final Map<String, dynamic> customer;
  const _CustomerCard({required this.customer});

  @override
  Widget build(BuildContext context) {
    final tags = (customer['tags'] as List<dynamic>).cast<String>();
    final isOptedOut = customer['isOptedOut'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: isOptedOut
                ? AppColors.criticalRedLight
                : AppColors.oceanBlueLight,
            child: Text(
              (customer['name'] as String)[0],
              style: TextStyle(
                color: isOptedOut ? AppColors.criticalRed : AppColors.oceanBlue,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        customer['name'] as String,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      customer['lastInteraction'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  customer['phone'] as String,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    if (isOptedOut)
                      _TagChip(label: 'Opted Out', color: AppColors.criticalRed, bgColor: AppColors.criticalRedLight),
                    ...tags.where((t) => t != 'opted_out').take(2).map((tag) =>
                      _TagChip(
                        label: _formatTag(tag),
                        color: AppColors.oceanBlue,
                        bgColor: AppColors.oceanBlueLight,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTag(String tag) {
    switch (tag) {
      case 'warm_lead': return 'Warm Lead';
      case 'recent_buyer': return 'Recent Buyer';
      case 'campaign_responder': return 'Campaign Reply';
      case 'high_interest': return 'High Interest';
      case 'inactive': return 'Inactive';
      default: return tag;
    }
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  const _TagChip({required this.label, required this.color, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline_rounded, size: 56, color: AppColors.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 12),
          Text('No customers match this filter', style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 4),
          Text('Try a different filter or search term', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
