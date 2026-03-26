import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/mock_data.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String? _selectedPack;

  @override
  Widget build(BuildContext context) {
    final fillPercent = (MockData.walletBalance / 2200).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Text('Wallet', style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Balance Card ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text('Current Balance', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 4),
                          Text(
                            '${MockData.walletBalance}',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 48,
                              fontWeight: FontWeight.w800,
                              color: AppColors.oceanBlue,
                            ),
                          ),
                          Text('Credits', style: Theme.of(context).textTheme.bodyMedium),
                          const SizedBox(height: 20),

                          // Fill meter
                          Container(
                            height: 16,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: fillPercent,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.oceanBlue,
                                      fillPercent > 0.5 ? AppColors.emeraldGreen : AppColors.sunsetOrange,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Recharge Packs ──
                    Text('Recharge Packs', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),

                    ...MockData.pricingPacks.map((pack) {
                      final isSelected = _selectedPack == pack['code'];
                      return GestureDetector(
                        onTap: () => setState(() => _selectedPack = pack['code'] as String),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? AppColors.oceanBlue : AppColors.border,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isSelected ? AppColors.oceanBlue : Colors.transparent,
                                  border: Border.all(
                                    color: isSelected ? AppColors.oceanBlue : AppColors.border,
                                    width: 2,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          pack['name'] as String,
                                          style: Theme.of(context).textTheme.titleMedium,
                                        ),
                                        if (pack['badge'] != null) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: AppColors.emeraldGreenLight,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              pack['badge'] as String,
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: AppColors.emeraldGreen,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${pack['credits']} Credits',
                                      style: Theme.of(context).textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${pack['price']}',
                                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppColors.oceanBlue,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 24),

                    // ── Recent Ledger ──
                    Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        children: MockData.walletLedger.map((entry) {
                          final isRecharge = entry['type'] == 'recharge';
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: isRecharge ? AppColors.emeraldGreenLight : AppColors.criticalRedLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    isRecharge ? Icons.add_rounded : Icons.remove_rounded,
                                    color: isRecharge ? AppColors.emeraldGreen : AppColors.criticalRed,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry['reason'] as String,
                                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        entry['date'] as String,
                                        style: Theme.of(context).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${(entry['delta'] as int) > 0 ? '+' : ''}${entry['delta']}',
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: isRecharge ? AppColors.emeraldGreen : AppColors.criticalRed,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),

            // ── Sticky Recharge CTA ──
            if (_selectedPack != null)
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, -2)),
                  ],
                ),
                child: SafeArea(
                  child: ElevatedButton(
                    onPressed: () {
                      final pack = MockData.pricingPacks.firstWhere((p) => p['code'] == _selectedPack);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Opening payment for ${pack['name']}... ₹${pack['price']}'),
                          backgroundColor: AppColors.oceanBlue,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    },
                    child: Text('Recharge Now — ₹${MockData.pricingPacks.firstWhere((p) => p['code'] == _selectedPack)['price']}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
