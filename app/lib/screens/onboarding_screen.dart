import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../core/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  bool _isListening = false;
  bool _hasTranscript = false;
  late AnimationController _pulseController;
  String _transcript = '';

  final _sampleTranscript =
      'My shop name is Vikram Auto Parts. We sell car spare parts, batteries, wipers, brake pads, and filters. Located in Pune, near MG Road.';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _startListening() {
    setState(() => _isListening = true);
    _pulseController.repeat(reverse: true);

    // Simulate voice transcription
    int charIndex = 0;
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 30));
      if (charIndex < _sampleTranscript.length && mounted) {
        setState(() {
          charIndex++;
          _transcript = _sampleTranscript.substring(0, charIndex);
        });
        return true;
      } else {
        if (mounted) {
          setState(() {
            _isListening = false;
            _hasTranscript = true;
          });
          _pulseController.stop();
          _pulseController.reset();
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
          onPressed: () => context.go('/welcome'),
        ),
        title: const Text('Shop Setup'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // ── Progress Indicator ──
              const SizedBox(height: 8),
              Row(
                children: [
                  _StepDot(label: 'Shop Info', isActive: true, isCompleted: false),
                  Expanded(child: Container(height: 2, color: AppColors.border)),
                  _StepDot(label: 'Contacts', isActive: false, isCompleted: false),
                  Expanded(child: Container(height: 2, color: AppColors.border)),
                  _StepDot(label: 'Number', isActive: false, isCompleted: false),
                ],
              ),

              const SizedBox(height: 36),

              // ── Instruction ──
              Text(
                'Tell us about your shop',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You can speak naturally.\nWe\'ll fill this for you.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // ── Microphone Button ──
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  final scale = _isListening ? 1.0 + (_pulseController.value * 0.15) : 1.0;
                  return Transform.scale(
                    scale: scale,
                    child: GestureDetector(
                      onTap: _isListening ? null : _startListening,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.sunsetOrange,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.sunsetOrange.withOpacity(_isListening ? 0.4 : 0.25),
                              blurRadius: _isListening ? 30 : 16,
                              spreadRadius: _isListening ? 8 : 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          _isListening ? Icons.mic_rounded : Icons.mic_none_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Text(
                _isListening ? 'Listening...' : 'Tap to speak',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _isListening ? AppColors.sunsetOrange : AppColors.textSecondary,
                  fontWeight: _isListening ? FontWeight.w600 : FontWeight.w400,
                ),
              ),

              const SizedBox(height: 28),

              // ── Transcript Card ──
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Transcript',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (_hasTranscript)
                            Icon(Icons.edit_rounded, size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Text(
                            _transcript.isEmpty
                                ? 'Your shop details will appear here as you speak...'
                                : _transcript,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: _transcript.isEmpty ? AppColors.textSecondary : AppColors.textPrimary,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Bottom Actions ──
              if (_hasTranscript) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _transcript = '';
                          _hasTranscript = false;
                        });
                      },
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('Speak again'),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: const Text('Edit text'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              ElevatedButton(
                onPressed: _hasTranscript ? () => context.go('/contacts') : null,
                child: const Text('Continue'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/contacts'),
                child: const Text('Skip and type manually'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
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
            color: isCompleted
                ? AppColors.emeraldGreen
                : isActive
                    ? AppColors.oceanBlue
                    : AppColors.border,
            shape: BoxShape.circle,
          ),
          child: isCompleted
              ? const Icon(Icons.check_rounded, color: Colors.white, size: 16)
              : null,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isActive ? AppColors.oceanBlue : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
