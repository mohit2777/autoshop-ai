import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class ProvisioningScreen extends StatefulWidget {
  const ProvisioningScreen({super.key});

  @override
  State<ProvisioningScreen> createState() => _ProvisioningScreenState();
}

class _ProvisioningScreenState extends State<ProvisioningScreen>
    with SingleTickerProviderStateMixin {
  bool _isReady = false;
  late AnimationController _progressController;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..forward();

    _progressController.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _isReady = true);
      }
    });
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/contacts'),
        ),
        title: const Text('Setup'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // ── Progress ──
              const SizedBox(height: 8),
              Row(
                children: [
                  _StepDot(label: 'Shop Info', isCompleted: true),
                  Expanded(child: Container(height: 2, color: AppColors.emeraldGreen)),
                  _StepDot(label: 'Contacts', isCompleted: true),
                  Expanded(child: Container(height: 2, color: AppColors.emeraldGreen)),
                  _StepDot(label: 'Number', isActive: true),
                ],
              ),

              const Spacer(),

              // ── Hero Card ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: Column(
                  children: [
                    // ── Progress Ring ──
                    SizedBox(
                      width: 100,
                      height: 100,
                      child: AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: _isReady ? 1.0 : _progressController.value,
                                  strokeWidth: 4,
                                  backgroundColor: AppColors.border,
                                  valueColor: AlwaysStoppedAnimation(
                                    _isReady ? AppColors.emeraldGreen : AppColors.oceanBlue,
                                  ),
                                ),
                              ),
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: _isReady
                                      ? AppColors.emeraldGreenLight
                                      : AppColors.oceanBlueLight,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _isReady ? Icons.check_rounded : Icons.phone_android_rounded,
                                  color: _isReady ? AppColors.emeraldGreen : AppColors.oceanBlue,
                                  size: 30,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _isReady
                          ? 'Your business number is ready!'
                          : 'Connecting your business number...',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    if (_isReady)
                      Text(
                        '+91 98765 43210',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.emeraldGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // ── Value Rows ──
              _ValueRow(icon: Icons.reply_rounded, text: 'Receive customer replies', color: AppColors.oceanBlue),
              const SizedBox(height: 12),
              _ValueRow(icon: Icons.qr_code_rounded, text: 'Capture walk-in leads from QR', color: AppColors.emeraldGreen),
              const SizedBox(height: 12),
              _ValueRow(icon: Icons.campaign_rounded, text: 'Send approved campaigns safely', color: AppColors.sunsetOrange),

              const SizedBox(height: 20),

              if (!_isReady)
                Text(
                  'This usually takes a short time.\nYou can continue once it\'s ready.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),

              const Spacer(),

              ElevatedButton(
                onPressed: _isReady ? () => context.go('/home') : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isReady ? AppColors.emeraldGreen : null,
                ),
                child: Text(_isReady ? 'Start Using Vyapar Pilot AI' : 'Waiting...'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _ValueRow({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 14),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepDot({required this.label, this.isActive = false, this.isCompleted = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isCompleted ? AppColors.emeraldGreen : isActive ? AppColors.oceanBlue : AppColors.border,
            shape: BoxShape.circle,
          ),
          child: isCompleted ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isActive ? AppColors.oceanBlue : isCompleted ? AppColors.emeraldGreen : AppColors.textSecondary,
            fontWeight: isActive || isCompleted ? FontWeight.w600 : FontWeight.w400,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
