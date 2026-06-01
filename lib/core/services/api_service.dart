import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/token_storage.dart';

/// خدمة الـ API المركزية
/// كل طلبات HTTP تمر عبر هذه الخدمة
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final Duration _timeout = const Duration(seconds: 30);

  // ─── بناء Headers ─────────────────────────────────────
  Future<Map<String, String>> _buildHeaders({bool withAuth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
    };
    if (withAuth) {
      final token = await TokenStorage.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // ─── معالجة الاستجابة ──────────────────────────────────
  ApiResponse _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    dynamic body;

    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } catch (_) {
      body = response.body;
    }

    if (statusCode >= 200 && statusCode < 300) {
      return ApiResponse(success: true, data: body, statusCode: statusCode);
    } else if (statusCode == 401) {
      return ApiResponse(
        success: false,
        message: 'انتهت جلستك، يرجى تسجيل الدخول مجددًا',
        statusCode: statusCode,
      );
    } else if (statusCode == 403) {
      return ApiResponse(
        success: false,
        message: 'غير مصرح لك بهذا الإجراء',
        statusCode: statusCode,
      );
    } else {
      final message = (body is Map && body.containsKey('message'))
          ? body['message']
          : 'حدث خطأ في الخادم ($statusCode)';
      return ApiResponse(
        success: false,
        message: message.toString(),
        statusCode: statusCode,
      );
    }
  }

  // ─── GET ───────────────────────────────────────────────
  Future<ApiResponse> get(
    String url, {
    Map<String, String>? queryParams,
    bool withAuth = true,
  }) async {
    try {
      final uri = Uri.parse(url).replace(queryParameters: queryParams);
      final headers = await _buildHeaders(withAuth: withAuth);
      final response = await http.get(uri, headers: headers).timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
      );
    }
  }

  // ─── POST ──────────────────────────────────────────────
  Future<ApiResponse> post(
    String url,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    try {
      final uri = Uri.parse(url);
      final headers = await _buildHeaders(withAuth: withAuth);
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
      );
    }
  }

  // ─── PUT ───────────────────────────────────────────────
  Future<ApiResponse> put(
    String url,
    Map<String, dynamic> body, {
    bool withAuth = true,
  }) async {
    try {
      final uri = Uri.parse(url);
      final headers = await _buildHeaders(withAuth: withAuth);
      final response = await http
          .put(uri, headers: headers, body: jsonEncode(body))
          .timeout(_timeout);
      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
      );
    }
  }
}

/// نموذج الاستجابة الموحد
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;
  final int? statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.statusCode,
  });
}
