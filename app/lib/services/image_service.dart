import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../core/env_config.dart';

/// Imagen 4 — campaign creative generation and product photo enhancement.
class ImageService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// Enhance a product photo for campaign use.
  /// Takes raw product photo bytes, returns enhanced image bytes.
  static Future<Uint8List> enhanceProductImage({
    required Uint8List imageBytes,
    required String shopName,
    required String productDescription,
    String style = 'professional product showcase with clean background',
  }) async {
    final base64Image = base64Encode(imageBytes);

    // Use Gemini model for image editing (Imagen 4 doesn't support image-to-image via REST yet)
    final url = Uri.parse(
      '$_baseUrl/${EnvConfig.geminiModel}:generateContent?key=${EnvConfig.geminiApiKey}',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'text':
                  'Enhance this product image for a WhatsApp marketing campaign. '
                      'Shop: $shopName. Product: $productDescription. '
                      'Style: $style. '
                      'Make it professional, bright, and appealing for Indian retail customers.',
            },
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Image,
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'responseModalities': ['image', 'text'],
        'imageSizeOptions': {
          'width': 1024,
          'height': 1024,
        },
      },
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw ImageServiceException(
        'Gemini API error: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body);
    final parts = data['candidates'][0]['content']['parts'] as List;

    for (final part in parts) {
      if (part['inlineData'] != null) {
        return base64Decode(part['inlineData']['data'] as String);
      }
    }

    throw ImageServiceException('No image returned from Gemini API');
  }

  /// Generate campaign creative from text description using Imagen 4.
  static Future<Uint8List> generateCampaignCreative({
    required String shopName,
    required String campaignTitle,
    required String offerText,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/${EnvConfig.imagenModel}:predict?key=${EnvConfig.geminiApiKey}',
    );

    final body = jsonEncode({
      'instances': [
        {
          'prompt':
              'A WhatsApp campaign banner for an Indian retail shop. '
                  'Shop name: $shopName. Campaign: $campaignTitle. '
                  'Offer: $offerText. '
                  'Style: vibrant, professional, mobile-optimized, with bold text overlay. '
                  'Do NOT include any human faces. Use product and shop imagery.',
        },
      ],
      'parameters': {
        'sampleCount': 1,
        'aspectRatio': '1:1',
        'outputOptions': {
          'mimeType': 'image/jpeg',
        },
      },
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw ImageServiceException(
        'Imagen 4 API error: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body);
    final predictions = data['predictions'] as List;

    if (predictions.isNotEmpty && predictions[0]['bytesBase64Encoded'] != null) {
      return base64Decode(predictions[0]['bytesBase64Encoded'] as String);
    }

    throw ImageServiceException('No image returned from Imagen 4 API');
  }
}

class ImageServiceException implements Exception {
  final String message;
  final String? details;
  ImageServiceException(this.message, [this.details]);

  @override
  String toString() =>
      'ImageServiceException: $message${details != null ? '\n$details' : ''}';
}
