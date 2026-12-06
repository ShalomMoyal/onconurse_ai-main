import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../../../core/config/app_config.dart';
import '../../chat/data/ai_service.dart';
import '../domain/drug.dart';

class ExtractedDrug {
  const ExtractedDrug({required this.drug, required this.lowConfidence});

  final Drug drug;
  final bool lowConfidence;

  factory ExtractedDrug.fromJson(Map<String, dynamic> json) {
    String s(String key) => (json[key] ?? '').toString().trim();
    return ExtractedDrug(
      lowConfidence: json['confidence'] == 'low',
      drug: Drug(
        id: '',
        genericName: s('genericName'),
        brandName: s('brandName'),
        classification: s('classification'),
        indications: s('indications'),
        nursingPoints: s('nursingPoints'),
        commonEffects: s('commonEffects'),
        seriousEffects: s('seriousEffects'),
      ),
    );
  }
}

class DrugExtractionService {
  DrugExtractionService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  Future<List<ExtractedDrug>> extract({
    required String filename,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('${AppConfig.gatewayUrl}/v1/extract-drugs'),
            headers: AppConfig.headers,
            body: jsonEncode({
              'filename': filename,
              'mimeType': mimeType,
              'dataBase64': base64Encode(bytes),
            }),
          )
          .timeout(const Duration(seconds: 180));

      if (response.statusCode != 200) {
        throw AiGatewayException(gatewayErrorMessage(response));
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return (body['drugs'] as List)
          .map((e) => ExtractedDrug.fromJson(e as Map<String, dynamic>))
          .where((e) => e.drug.genericName.isNotEmpty)
          .toList();
    } on AiGatewayException {
      rethrow;
    } on TimeoutException {
      throw const AiGatewayException('עיבוד המסמך לקח יותר מדי זמן. נסי קובץ קטן יותר.');
    } on http.ClientException {
      throw const AiGatewayException('לא ניתן היה להתחבר לשרת. בדקי חיבור אינטרנט וכתובת השרת.');
    } catch (e) {
      throw AiGatewayException('אירעה שגיאה בעיבוד המסמך: $e');
    }
  }
}
