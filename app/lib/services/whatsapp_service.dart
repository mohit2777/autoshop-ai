import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/env_config.dart';

/// Gupshup WhatsApp API integration for outbound campaigns and template submission.
class WhatsappService {
  static const _baseUrl = 'https://partner.gupshup.io/partner/app';

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'apikey': EnvConfig.gupshupApiKey,
      };

  /// Request a virtual WhatsApp number for a shop
  static Future<Map<String, dynamic>> provisionNumber({
    required String shopName,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/${EnvConfig.gupshupAppName}/provision'),
      headers: _headers,
      body: jsonEncode({'shop_name': shopName}),
    );
    return _handleResponse(response);
  }

  /// Submit a campaign template for WhatsApp approval
  static Future<Map<String, dynamic>> submitTemplate({
    required String templateName,
    required String category,
    required String bodyText,
    List<String>? quickActions,
    String? mediaUrl,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/${EnvConfig.gupshupAppName}/templates'),
      headers: _headers,
      body: jsonEncode({
        'elementName': templateName,
        'category': category,
        'body': bodyText,
        'buttons': quickActions
            ?.map((a) => {'type': 'QUICK_REPLY', 'text': a})
            .toList(),
        if (mediaUrl != null) 'header': {'type': 'IMAGE', 'url': mediaUrl},
      }),
    );
    return _handleResponse(response);
  }

  /// Send a campaign message to a customer
  static Future<Map<String, dynamic>> sendMessage({
    required String fromNumber,
    required String toNumber,
    required String templateId,
    Map<String, String>? templateParams,
  }) async {
    final response = await http.post(
      Uri.parse('https://api.gupshup.io/wa/api/v1/msg'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'apikey': EnvConfig.gupshupApiKey,
      },
      body: {
        'channel': 'whatsapp',
        'source': fromNumber,
        'destination': toNumber,
        'src.name': EnvConfig.gupshupAppName,
        'template': jsonEncode({
          'id': templateId,
          'params': templateParams?.values.toList() ?? [],
        }),
      },
    );
    return _handleResponse(response);
  }

  /// Send a direct text reply (for owner or AI replies)
  static Future<Map<String, dynamic>> sendReply({
    required String fromNumber,
    required String toNumber,
    required String message,
  }) async {
    final response = await http.post(
      Uri.parse('https://api.gupshup.io/wa/api/v1/msg'),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'apikey': EnvConfig.gupshupApiKey,
      },
      body: {
        'channel': 'whatsapp',
        'source': fromNumber,
        'destination': toNumber,
        'src.name': EnvConfig.gupshupAppName,
        'message': jsonEncode({'type': 'text', 'text': message}),
      },
    );
    return _handleResponse(response);
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw WhatsappServiceException(
      'Gupshup API error: ${response.statusCode}',
      response.body,
    );
  }
}

class WhatsappServiceException implements Exception {
  final String message;
  final String? details;
  WhatsappServiceException(this.message, [this.details]);

  @override
  String toString() =>
      'WhatsappServiceException: $message${details != null ? '\n$details' : ''}';
}
