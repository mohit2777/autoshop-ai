import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/env_config.dart';

/// Gemini 2.5 Flash Native Audio Dialog — real-time voice conversation
/// using the Live API via WebSocket.
class VoiceDialogService {
  static const _wsBaseUrl =
      'wss://generativelanguage.googleapis.com/ws/google.ai.generativelanguage.v1beta.GenerativeService.BidiGenerateContent';

  WebSocketChannel? _channel;
  bool _isConnected = false;

  /// Callbacks
  void Function(String text)? onTranscript;
  void Function(Uint8List audioData)? onAudioResponse;
  void Function(String error)? onError;
  void Function()? onConnected;
  void Function()? onDisconnected;

  bool get isConnected => _isConnected;

  /// Connect to Gemini Live API with shop context.
  Future<void> connect({
    required String shopName,
    required String shopCategory,
    String? shopContext,
  }) async {
    try {
      final uri = Uri.parse(
        '$_wsBaseUrl?key=${EnvConfig.geminiApiKey}',
      );

      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;

      // Send setup message with model config and shop context
      final setupMessage = jsonEncode({
        'setup': {
          'model': 'models/${EnvConfig.geminiLiveModel}',
          'generationConfig': {
            'responseModalities': ['AUDIO'],
            'speechConfig': {
              'voiceConfig': {
                'prebuiltVoiceConfig': {
                  'voiceName': 'Kore',
                },
              },
            },
          },
          'systemInstruction': {
            'parts': [
              {
                'text': 'You are a helpful AI business assistant for "$shopName", '
                    'a $shopCategory retail shop in India. '
                    'Speak in a friendly, professional tone. '
                    'Help the shop owner with campaign ideas, customer insights, '
                    'and business strategy. Keep responses concise and actionable. '
                    '${shopContext ?? ''}'
                    'If asked about specific customer data you do not have, '
                    'say you will need to check the dashboard.',
              },
            ],
          },
          'tools': [
            {'googleSearch': {}},
          ],
        },
      });

      _channel!.sink.add(setupMessage);

      // Listen for responses
      _channel!.stream.listen(
        (message) => _handleMessage(message),
        onError: (error) {
          _isConnected = false;
          onError?.call('WebSocket error: $error');
          onDisconnected?.call();
        },
        onDone: () {
          _isConnected = false;
          onDisconnected?.call();
        },
      );

      _isConnected = true;
      onConnected?.call();
    } catch (e) {
      _isConnected = false;
      onError?.call('Failed to connect: $e');
    }
  }

  /// Send audio data (PCM 16-bit, 16kHz, mono) to the model.
  void sendAudio(Uint8List audioBytes) {
    if (!_isConnected || _channel == null) return;

    final message = jsonEncode({
      'realtimeInput': {
        'mediaChunks': [
          {
            'mimeType': 'audio/pcm;rate=16000',
            'data': base64Encode(audioBytes),
          },
        ],
      },
    });

    _channel!.sink.add(message);
  }

  /// Send a text message (for hybrid text+voice interactions).
  void sendText(String text) {
    if (!_isConnected || _channel == null) return;

    final message = jsonEncode({
      'clientContent': {
        'turns': [
          {
            'role': 'user',
            'parts': [
              {'text': text},
            ],
          },
        ],
        'turnComplete': true,
      },
    });

    _channel!.sink.add(message);
  }

  /// Handle incoming WebSocket messages.
  void _handleMessage(dynamic rawMessage) {
    try {
      final data = jsonDecode(rawMessage as String) as Map<String, dynamic>;

      // Setup complete acknowledgment
      if (data.containsKey('setupComplete')) {
        return;
      }

      // Server content (model response)
      if (data.containsKey('serverContent')) {
        final serverContent = data['serverContent'] as Map<String, dynamic>;
        final modelTurn = serverContent['modelTurn'] as Map<String, dynamic>?;

        if (modelTurn != null) {
          final parts = modelTurn['parts'] as List?;
          if (parts != null) {
            for (final part in parts) {
              // Text transcript
              if (part['text'] != null) {
                onTranscript?.call(part['text'] as String);
              }
              // Audio data
              if (part['inlineData'] != null) {
                final audioBase64 =
                    part['inlineData']['data'] as String;
                onAudioResponse?.call(base64Decode(audioBase64));
              }
            }
          }
        }
      }
    } catch (e) {
      onError?.call('Failed to parse response: $e');
    }
  }

  /// Disconnect from the Live API.
  void disconnect() {
    _channel?.sink.close();
    _channel = null;
    _isConnected = false;
    onDisconnected?.call();
  }
}
