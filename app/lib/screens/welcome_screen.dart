import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';
import '../providers/auth_provider.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 48),
              // ── Wordmark ──
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.oceanBlue,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Vyapar Pilot AI',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.oceanBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'AI helper for customer marketing & replies',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 36),

              // ── Hero Text ──
              Text(
                'Run customer offers\nand replies from\none simple app.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 28,
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 32),

              // ── Benefit Cards ──
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _BenefitCard(
                        icon: Icons.people_alt_rounded,
                        iconColor: AppColors.oceanBlue,
                        title: 'Build customer list automatically',
                        subtitle: 'Import from contacts & QR scans',
                      ),
                      const SizedBox(height: 12),
                      _BenefitCard(
                        icon: Icons.campaign_rounded,
                        iconColor: AppColors.emeraldGreen,
                        title: 'Create WhatsApp campaigns with AI',
                        subtitle: 'Just talk — AI builds the campaign',
                      ),
                      const SizedBox(height: 12),
                      _BenefitCard(
                        icon: Icons.smart_toy_rounded,
                        iconColor: AppColors.sunsetOrange,
                        title: 'Let AI handle simple replies',
                        subtitle: 'You only step in when needed',
                      ),

                      const SizedBox(height: 24),

                      // ── Product Preview Strip ──
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.chat_bubble_rounded, color: AppColors.emeraldGreen, size: 28),
                                    const SizedBox(height: 4),
                                    Text('AI Chat', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.campaign_rounded, color: AppColors.oceanBlue, size: 28),
                                    const SizedBox(height: 4),
                                    Text('Campaigns', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Actions ──
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () async {
                          try {
                            await ref.read(authProvider.notifier).loginWithGoogle();
                            if (context.mounted) {
                              if (ref.read(authProvider).shop != null) {
                                context.go('/home');
                              } else {
                                context.go('/onboarding');
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Sign in failed: $e')),
                              );
                            }
                          }
                        },
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                  label: authState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Continue with Google'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.oceanBlue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: authState.isLoading ? null : () => context.go('/onboarding'),
                  child: const Text('Start Setup Manually'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: authState.isLoading ? null : () => context.go('/home'),
                child: const Text('I already have an account'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  const _BenefitCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
