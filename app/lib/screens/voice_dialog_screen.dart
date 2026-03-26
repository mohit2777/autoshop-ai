import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../services/voice_dialog_service.dart';

class VoiceDialogScreen extends ConsumerStatefulWidget {
  final String shopName;
  final String shopCategory;

  const VoiceDialogScreen({
    super.key,
    required this.shopName,
    required this.shopCategory,
  });

  @override
  ConsumerState<VoiceDialogScreen> createState() => _VoiceDialogScreenState();
}

class _VoiceDialogScreenState extends ConsumerState<VoiceDialogScreen>
    with SingleTickerProviderStateMixin {
  final VoiceDialogService _voiceService = VoiceDialogService();
  late AnimationController _pulseController;

  bool _isListening = false;
  bool _isConnected = false;
  bool _isConnecting = false;
  final List<_ChatBubble> _transcript = [];
  String _currentAiText = '';

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _voiceService.onConnected = () {
      if (mounted) setState(() => _isConnected = true);
    };

    _voiceService.onDisconnected = () {
      if (mounted) {
        setState(() {
          _isConnected = false;
          _isConnecting = false;
          _isListening = false;
        });
        _pulseController.stop();
      }
    };

    _voiceService.onTranscript = (text) {
      if (mounted) {
        setState(() {
          _currentAiText += text;
          // Update the latest AI bubble or create one
          if (_transcript.isNotEmpty && !_transcript.last.isUser) {
            _transcript.last = _ChatBubble(text: _currentAiText, isUser: false);
          } else {
            _transcript.add(_ChatBubble(text: _currentAiText, isUser: false));
          }
        });
      }
    };

    _voiceService.onError = (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    };

    _connectToAI();
  }

  Future<void> _connectToAI() async {
    setState(() => _isConnecting = true);
    await _voiceService.connect(
      shopName: widget.shopName,
      shopCategory: widget.shopCategory,
    );
    setState(() => _isConnecting = false);
  }

  void _toggleListening() {
    setState(() {
      _isListening = !_isListening;
      if (_isListening) {
        _currentAiText = '';
        _transcript.add(const _ChatBubble(text: '🎙️ Listening...', isUser: true));
        _pulseController.repeat(reverse: true);
        // In production: start recording audio from mic and call
        // _voiceService.sendAudio(audioBytes) in a stream
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    });
  }

  @override
  void dispose() {
    _voiceService.disconnect();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E21),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Voice Assistant',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            Text(
              _isConnected
                  ? '● Connected'
                  : _isConnecting
                      ? '○ Connecting...'
                      : '○ Disconnected',
              style: TextStyle(
                fontSize: 12,
                color: _isConnected ? AppColors.emeraldGreen : Colors.grey,
              ),
            ),
          ],
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isConnecting ? null : _connectToAI,
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Transcript Area ──
          Expanded(
            child: _transcript.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.record_voice_over_rounded,
                          size: 64,
                          color: Colors.white.withOpacity(0.15),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tap the mic to talk to your\nAI Business Assistant',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    reverse: true,
                    itemCount: _transcript.length,
                    itemBuilder: (context, index) {
                      final bubble =
                          _transcript[_transcript.length - 1 - index];
                      return _buildChatBubble(bubble);
                    },
                  ),
          ),

          // ── Mic Button Area ──
          Container(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: GestureDetector(
                onTap: _isConnected ? _toggleListening : null,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseController.value * 0.15);
                    return Transform.scale(
                      scale: _isListening ? scale : 1.0,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _isListening
                                ? [
                                    const Color(0xFFFF6B6B),
                                    const Color(0xFFEE5A24),
                                  ]
                                : _isConnected
                                    ? [
                                        AppColors.oceanBlue,
                                        const Color(0xFF6C5CE7),
                                      ]
                                    : [Colors.grey, Colors.grey.shade700],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: _isListening
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFFFF6B6B)
                                        .withOpacity(0.4),
                                    blurRadius: 24,
                                    spreadRadius: 4,
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          _isListening
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatBubble(_ChatBubble bubble) {
    return Align(
      alignment: bubble.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: BoxDecoration(
          color: bubble.isUser
              ? AppColors.oceanBlue.withOpacity(0.2)
              : Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: bubble.isUser
                ? AppColors.oceanBlue.withOpacity(0.3)
                : Colors.white.withOpacity(0.1),
          ),
        ),
        child: Text(
          bubble.text,
          style: TextStyle(
            color: bubble.isUser ? AppColors.oceanBlue : Colors.white,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _ChatBubble {
  final String text;
  final bool isUser;

  const _ChatBubble({required this.text, required this.isUser});
}
