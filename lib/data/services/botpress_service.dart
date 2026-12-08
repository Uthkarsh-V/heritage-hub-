import 'dart:convert';
import 'package:http/http.dart' as http;

/// Botpress Cloud Chat API integration for "Hub Mitra" AI Heritage Bot.
/// Configure via `--dart-define=BOTPRESS_WEBHOOK_ID=...` or in Settings.
class BotpressService {
  BotpressService({
    String? webhookId,
    http.Client? httpClient,
  })  : _webhookId = webhookId ??
            const String.fromEnvironment('BOTPRESS_WEBHOOK_ID', defaultValue: ''),
        _client = httpClient ?? http.Client();

  final String _webhookId;
  final http.Client _client;

  bool get isConfigured => _webhookId.isNotEmpty;

  String? _userKey;
  String? _conversationId;

  Future<String?> sendMessage({
    required String text,
    required String languageCode,
    required String district,
    String mode = 'general',
  }) async {
    if (!isConfigured) {
      return null; // Caller uses multilingual local Hub Mitra fallback
    }

    try {
      final baseUrl = 'https://chat.botpress.cloud/$_webhookId';
      if (_userKey == null) {
        final userRes = await _client.post(
          Uri.parse('$baseUrl/users'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': 'HeritageExplorer',
            'tags': {'language': languageCode, 'district': district},
          }),
        );
        if (userRes.statusCode >= 200 && userRes.statusCode < 300) {
          final data = jsonDecode(userRes.body) as Map<String, dynamic>;
          _userKey = data['key'] as String?;
        }
      }

      if (_userKey == null) return null;

      if (_conversationId == null) {
        final convRes = await _client.post(
          Uri.parse('$baseUrl/conversations'),
          headers: {
            'Content-Type': 'application/json',
            'x-user-key': _userKey!,
          },
          body: jsonEncode({}),
        );
        if (convRes.statusCode >= 200 && convRes.statusCode < 300) {
          final data = jsonDecode(convRes.body) as Map<String, dynamic>;
          final conv = data['conversation'] as Map<String, dynamic>?;
          _conversationId = conv?['id'] as String?;
        }
      }

      if (_conversationId == null) return null;

      await _client.post(
        Uri.parse('$baseUrl/messages'),
        headers: {
          'Content-Type': 'application/json',
          'x-user-key': _userKey!,
        },
        body: jsonEncode({
          'conversationId': _conversationId,
          'payload': {
            'type': 'text',
            'text': '[$languageCode | $district | $mode] $text',
          },
        }),
      );

      // Brief poll for Botpress bot reply
      await Future<void>.delayed(const Duration(milliseconds: 900));
      final listRes = await _client.get(
        Uri.parse('$baseUrl/conversations/$_conversationId/messages'),
        headers: {'x-user-key': _userKey!},
      );
      if (listRes.statusCode >= 200 && listRes.statusCode < 300) {
        final decoded = jsonDecode(listRes.body) as Map<String, dynamic>;
        final msgs = (decoded['messages'] as List?) ?? [];
        for (final item in msgs) {
          final m = item as Map<String, dynamic>;
          if (m['userId'] != null && m['userId'].toString().startsWith('bot')) {
            final payload = m['payload'] as Map<String, dynamic>?;
            if (payload != null && payload['text'] != null) {
              return payload['text'].toString();
            }
          }
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
