import 'package:supabase_flutter/supabase_flutter.dart';

class ChatService {
  ChatService._();

  static final _client = Supabase.instance.client;

  /// Sends the user's message + recent history to the `ai-chat` Edge Function.
  static Future<String> sendMessage({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final res = await _client.functions.invoke(
      'ai-chat',
      body: {
        'message': message,
        'history': history,
      },
    );

    if (res.status != 200) {
      throw Exception('AI error: ${res.data}');
    }

    final data = res.data as Map<String, dynamic>;
    if (data['error'] != null) {
      throw Exception(data['error']);
    }
    return data['reply'] as String? ?? 'No reply 😕';
  }
}