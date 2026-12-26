import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_service.dart';

class ApiService {
  // Base URL - Tek yerden değiştirilebilir
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://example.invalid');

  // Standart headers (Token'ı ekle)
  static Future<Map<String, String>> _getHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    };

    // Token varsa ekle
    final token = await AuthService.getToken();
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    // Aktivitiyi güncelle (her API çağrısında)
    await AuthService.updateActivity();

    return headers;
  }

  // GET isteği
  static Future<dynamic> get(String endpoint, {Map<String, String>? queryParams}) async {
    try {
      Uri uri = Uri.parse('$baseUrl$endpoint');
      
      // Query parametreleri varsa ekle
      if (queryParams != null && queryParams.isNotEmpty) {
        uri = uri.replace(queryParameters: queryParams);
      }

      final headers = await _getHeaders();
      final response = await http.get(uri, headers: headers);

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Sunucuya bağlanılamadı: $e');
    }
  }

  // POST isteği
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders();
      
      
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Sunucuya bağlanılamadı: $e');
    }
  }

  // PUT isteği (ileride gerekebilir)
  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders();
      
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Sunucuya bağlanılamadı: $e');
    }
  }

  // DELETE isteği (ileride gerekebilir)
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final uri = Uri.parse('$baseUrl$endpoint');
      final headers = await _getHeaders();
      
      final response = await http.delete(uri, headers: headers);

      return _handleResponse(response);
    } catch (e) {
      throw Exception('Sunucuya bağlanılamadı: $e');
    }
  }

  // Response işleme - Tüm hataları burada yönet
  static dynamic _handleResponse(http.Response response) {
    try {
      final responseData = jsonDecode(response.body);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Başarılı (200-299 arası)
        // Eğer response direkt List ise onu döndür, değilse Map döndür
        if (responseData is List) {
          return responseData;
        }
        return responseData;
      } else {
        // Hata durumu
        final errorMessage = responseData is Map 
            ? (responseData['mesaj'] ?? 'Bilinmeyen bir hata oluştu.')
            : 'Bilinmeyen bir hata oluştu.';
        throw Exception(errorMessage);
      }
    } catch (e) {
      rethrow;
    }
  }
}

