import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class BackendService {
  BackendService(this.baseUrl);

  final String baseUrl;

  Uri _uri(String path) {
    final normalized = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$normalized$path');
  }

  Future<bool> healthCheck() async {
    final response = await http.get(_uri('/health')).timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) return false;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['ok'] == true && data['service'] == 'nova-fit-backend';
  }

  Future<String> sendCoachMessage({
    required String message,
    required List<Map<String, dynamic>> history,
    required Map<String, dynamic> context,
  }) async {
    final response = await http
        .post(
          _uri('/api/coach/chat'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'message': message, 'history': history, 'context': context}),
        )
        .timeout(const Duration(seconds: 18));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendException('Koç servisine bağlanılamadı.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['ok'] != true) {
      throw BackendException(data['error']?.toString() ?? 'Koç servisi yanıt veremedi.');
    }

    final reply = data['reply'];
    if (reply is Map<String, dynamic>) {
      return reply['text']?.toString() ?? 'Koç servisi boş yanıt döndürdü.';
    }
    return reply?.toString() ?? 'Koç servisi boş yanıt döndürdü.';
  }

  Future<Map<String, dynamic>> lookupBarcode(String barcode) async {
    final response = await http.get(_uri('/api/barcode/$barcode')).timeout(const Duration(seconds: 12));
    if (response.statusCode == 404) {
      throw BackendException('Ürün bulunamadı.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendException('Ürün veritabanına bağlanılamadı.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['ok'] != true || data['product'] is! Map) {
      throw BackendException(data['error']?.toString() ?? 'Ürün verisi alınamadı.');
    }
    return (data['product'] as Map).map((key, value) => MapEntry(key.toString(), value));
  }

  Future<Map<String, dynamic>> analyzeFoodPhoto({
    required File image,
    required Map<String, dynamic> context,
  }) async {
    final request = http.MultipartRequest('POST', _uri('/api/food/photo-analyze'));
    request.fields['context'] = jsonEncode(context);
    request.files.add(await http.MultipartFile.fromPath('image', image.path));
    final streamed = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BackendException('AI fotoğraf analizi için backend bağlantısı gerekli.');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['ok'] != true || data['result'] is! Map) {
      throw BackendException(data['error']?.toString() ?? 'Fotoğraf analizi yapılamadı.');
    }
    return (data['result'] as Map).map((key, value) => MapEntry(key.toString(), value));
  }
}

class BackendException implements Exception {
  BackendException(this.message);
  final String message;

  @override
  String toString() => message;
}
