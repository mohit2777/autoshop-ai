import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  bool _isImporting = false;
  bool _importComplete = false;
  int _importedCount = 0;

  void _startImport() {
    setState(() => _isImporting = true);

    // Simulate contact import
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (_importedCount < 47 && mounted) {
        setState(() => _importedCount++);
        return true;
      } else {
        if (mounted) {
          setState(() {
            _isImporting = false;
            _importComplete = true;
          });
        }
        return false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/onboarding'),
        ),
        title: const Text('Contacts'),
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
                  _StepDot(label: 'Shop Info', isActive: false, isCompleted: true),
                  Expanded(child: Container(height: 2, color: AppColors.emeraldGreen)),
                  _StepDot(label: 'Contacts', isActive: true, isCompleted: false),
                  Expanded(child: Container(height: 2, color: AppColors.border)),
                  _StepDot(label: 'Number', isActive: false, isCompleted: false),
                ],
              ),

              const SizedBox(height: 36),

              // ── Main Card ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.oceanBlueLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(Icons.contacts_rounded, color: AppColors.oceanBlue, size: 36),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Find your customers instantly',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We\'ll identify likely customers from your phonebook. Your contacts stay private and secure.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Import Progress / Preview ──
              if (_isImporting || _importComplete)
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _importComplete ? Icons.check_circle_rounded : Icons.sync_rounded,
                              color: AppColors.emeraldGreen,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _importComplete ? 'Import complete!' : 'Finding customers...',
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.emeraldGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: _importedCount / 47,
                          backgroundColor: AppColors.background,
                          valueColor: const AlwaysStoppedAnimation(AppColors.emeraldGreen),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$_importedCount likely customers found',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 16),
                        // Sample contacts
                        ..._sampleContacts.map((c) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.oceanBlueLight,
                                child: Text(c['name']![0], style: const TextStyle(color: AppColors.oceanBlue, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(c['name']!, style: Theme.of(context).textTheme.titleSmall),
                                  Text(c['phone']!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                                ],
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                )
              else
                const Spacer(),

              const SizedBox(height: 16),

              if (!_isImporting && !_importComplete) ...[
                ElevatedButton(
                  onPressed: _startImport,
                  child: const Text('Allow Contacts'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.go('/provisioning'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    foregroundColor: AppColors.textSecondary,
                  ),
                  child: const Text('Skip for now'),
                ),
              ] else ...[
                ElevatedButton(
                  onPressed: _importComplete ? () => context.go('/provisioning') : null,
                  child: const Text('Continue'),
                ),
              ],
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  static const _sampleContacts = [
    {'name': 'Rajesh Kumar', 'phone': '+91 94567 •••••'},
    {'name': 'Priya Sharma', 'phone': '+91 98112 •••••'},
    {'name': 'Amit Patel', 'phone': '+91 77889 •••••'},
    {'name': 'Manoj Verma', 'phone': '+91 70012 •••••'},
  ];
}

class _StepDot extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isCompleted;

  const _StepDot({required this.label, required this.isActive, required this.isCompleted});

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
