import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/env_config.dart';

/// Gemini 3.1 Flash Lite service implementing all 6 prompt families from the PRD.
class AiService {
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models';

  /// Generic Gemini API call with system instruction + user message.
  static Future<Map<String, dynamic>> _complete({
    required String systemPrompt,
    required String userMessage,
    double temperature = 0.7,
    int maxTokens = 1024,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/${EnvConfig.geminiModel}:generateContent?key=${EnvConfig.geminiApiKey}',
    );

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': userMessage},
          ],
        },
      ],
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': maxTokens,
        'responseMimeType': 'application/json',
      },
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw AiServiceException(
        'Gemini API error: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body);
    final content =
        data['candidates'][0]['content']['parts'][0]['text'] as String;
    return jsonDecode(content) as Map<String, dynamic>;
  }

  /// Generic chat with conversation history (for Strategy Room).
  static Future<String> chatWithHistory({
    required String systemPrompt,
    required List<Map<String, String>> messages,
    double temperature = 0.7,
  }) async {
    final url = Uri.parse(
      '$_baseUrl/${EnvConfig.geminiModel}:generateContent?key=${EnvConfig.geminiApiKey}',
    );

    // Convert OpenAI-style messages to Gemini contents format
    final contents = messages.map((m) {
      final role = m['role'] == 'assistant' ? 'model' : 'user';
      return {
        'role': role,
        'parts': [
          {'text': m['content'] ?? ''},
        ],
      };
    }).toList();

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': temperature,
        'maxOutputTokens': 1024,
      },
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw AiServiceException(
        'Gemini API error: ${response.statusCode}',
        response.body,
      );
    }

    final data = jsonDecode(response.body);
    return data['candidates'][0]['content']['parts'][0]['text'] as String;
  }

  // ── Prompt 1: Strategy Suggestion ──

  static Future<Map<String, dynamic>> generateStrategySuggestion({
    required String shopCategory,
    required String shopCity,
    required List<String> recentCampaigns,
    required int customerCount,
    required int warmLeadCount,
  }) async {
    return _complete(
      systemPrompt: '''You are a proactive marketing strategist for Indian retail shops.
Generate ONE campaign suggestion based on the shop context.
Use only information from inputs — never invent fake data.
If data is sparse, suggest a safe, low-risk campaign.

Output JSON:
{
  "suggestion_title": "string",
  "reason": "string",
  "recommended_audience": "string",
  "estimated_credit_cost": number,
  "cta_label": "string"
}''',
      userMessage: '''Shop: $shopCategory in $shopCity
Recent campaigns: ${recentCampaigns.join(', ')}
Total customers: $customerCount
Warm leads: $warmLeadCount
Current date: ${DateTime.now().toIso8601String().split('T')[0]}''',
      temperature: 0.8,
    );
  }

  // ── Prompt 2: Campaign Copy ──

  static Future<Map<String, dynamic>> generateCampaignCopy({
    required String shopName,
    required String shopCategory,
    required String objective,
    required String audienceDescription,
    String? ownerNotes,
  }) async {
    return _complete(
      systemPrompt: '''You are a WhatsApp campaign copywriter for Indian retail shops.
Generate a concise, retailer-friendly campaign caption with quick action buttons.
Keep language simple, use emojis sparingly, include a clear offer.
Avoid policy-sensitive or misleading claims.

Output JSON:
{
  "caption": "string (max 200 chars)",
  "quick_actions": ["string", "string", "string"],
  "compliance_notes": ["string"]
}''',
      userMessage: '''Shop: $shopName ($shopCategory)
Campaign objective: $objective
Target audience: $audienceDescription
${ownerNotes != null ? 'Owner notes: $ownerNotes' : ''}''',
      temperature: 0.8,
    );
  }

  // ── Prompt 3: Gatekeeper (Cheap Triage) ──

  static Future<Map<String, dynamic>> gatekeeperRoute({
    required String customerMessage,
    required String shopName,
  }) async {
    return _complete(
      systemPrompt: '''You are a low-cost message triage assistant for "$shopName" retail store.
Reply ONLY to greetings, acknowledgements, and simple routing interactions.
If the customer asks about price, availability, returns, discounts, complaints, or any fact you cannot verify, do NOT invent an answer — return a handoff signal.

Output JSON:
{
  "route": "gatekeeper_reply" or "handoff",
  "reply_text": "string (only if route=gatekeeper_reply)",
  "reason_code": "string"
}''',
      userMessage: customerMessage,
      temperature: 0.3,
      maxTokens: 256,
    );
  }

  // ── Prompt 4: Heavy RAG ──

  static Future<Map<String, dynamic>> heavyRagReply({
    required String customerMessage,
    required String shopProfile,
    required List<String> memoryChunks,
    required List<String> threadHistory,
  }) async {
    return _complete(
      systemPrompt: '''You are a knowledgeable customer service assistant for a retail shop.
Generate a helpful, context-aware reply using the shop information and retrieved memory.
If you are uncertain about any fact, set route to "handoff" instead of guessing.

Output JSON:
{
  "route": "rag_reply" or "handoff",
  "reply_text": "string",
  "confidence": 0.0 to 1.0,
  "suggested_tags": ["string"],
  "reason_code": "string"
}''',
      userMessage: '''Shop profile: $shopProfile

Retrieved context:
${memoryChunks.map((c) => '- $c').join('\n')}

Conversation so far:
${threadHistory.join('\n')}

Latest customer message: $customerMessage''',
      temperature: 0.4,
      maxTokens: 512,
    );
  }

  // ── Prompt 5: Template Rewrite ──

  static Future<Map<String, dynamic>> rewriteTemplate({
    required String originalText,
    required String rejectionReason,
  }) async {
    return _complete(
      systemPrompt: '''You repair rejected WhatsApp template messages.
Preserve the original offer meaning where possible.
Modify only wording needed for compliance or formatting.
If rejection reason is ambiguous, produce the safest compliant version.

Output JSON:
{
  "rewritten_text": "string",
  "changes_made": ["string"],
  "confidence": "high" or "medium" or "low"
}''',
      userMessage: '''Original: $originalText
Rejection reason: $rejectionReason''',
      temperature: 0.3,
    );
  }

  // ── Prompt 6: ROI Summary ──

  static Future<Map<String, dynamic>> generateRoiSummary({
    required String campaignTitle,
    required int audienceCount,
    required int repliesCount,
    required int creditsUsed,
  }) async {
    return _complete(
      systemPrompt: '''You explain campaign results in simple business language for Indian shop owners.
Keep it short, celebratory if good, constructive if poor.

Output JSON:
{
  "summary_text": "string",
  "next_action": "string",
  "top_responder_count": number
}''',
      userMessage: '''Campaign: $campaignTitle
Audience: $audienceCount people
Replies received: $repliesCount
Credits used: $creditsUsed''',
      temperature: 0.6,
      maxTokens: 256,
    );
  }
}

class AiServiceException implements Exception {
  final String message;
  final String? details;
  AiServiceException(this.message, [this.details]);

  @override
  String toString() =>
      'AiServiceException: $message${details != null ? '\n$details' : ''}';
}
