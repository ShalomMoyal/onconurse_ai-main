import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../domain/chat_message.dart';

/// The app talks only to the server-side gateway. Never place an API key in the app.
abstract class AiService {
  Future<ChatMessage> reply(String prompt);
}

class DemoAiService implements AiService {
  @override
  Future<ChatMessage> reply(String prompt) async => ChatMessage(
      text:
          'מצב הדגמה: חיבור AI עדיין לא הוגדר. בעת חיבור לשירות מאובטח, התשובה תכלול: הסבר קצר, דגשים סיעודיים, הדרכת מטופל וסימני אזהרה. יש לאמת כל מידע מול הנחיות מקומיות.',
      isUser: false,
      createdAt: DateTime.now());
}

class OpenAiGatewayService implements AiService {
  OpenAiGatewayService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<ChatMessage> reply(String prompt) async {
    try {
      final response = await _client
          .post(
            Uri.parse('${AppConfig.gatewayUrl}/v1/chat'),
            headers: AppConfig.headers,
            body: jsonEncode({'message': prompt}),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode != 200) {
        throw AiGatewayException(gatewayErrorMessage(response));
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return ChatMessage(
        text: body['answer'] as String,
        isUser: false,
        createdAt: DateTime.now(),
      );
    } on AiGatewayException {
      rethrow;
    } on TimeoutException {
      throw const AiGatewayException('השרת לא הגיב בזמן. נסי שוב בעוד רגע.');
    } on http.ClientException {
      throw const AiGatewayException('לא ניתן היה להתחבר לשרת. בדקי חיבור אינטרנט וכתובת השרת.');
    } catch (e) {
      throw AiGatewayException('אירעה שגיאה בתקשורת: $e');
    }
  }
}

/// Turns a gateway error response into a short Hebrew message.
String gatewayErrorMessage(http.Response response) {
  if (response.statusCode == 401) {
    return 'אין הרשאה לשרת. בדקי שמפתח הגישה באפליקציה תואם לשרת.';
  }
  if (response.statusCode == 429) {
    return 'יותר מדי בקשות. נסי שוב בעוד דקה.';
  }
  try {
    final body = jsonDecode(response.body);
    final error = body is Map ? body['error'] : null;
    if (error is String && error.isNotEmpty) return 'שגיאת שרת: $error';
  } catch (_) {}
  return 'שגיאת שרת (${response.statusCode}).';
}

class AiGatewayException implements Exception {
  const AiGatewayException(this.message);
  final String message;
}
