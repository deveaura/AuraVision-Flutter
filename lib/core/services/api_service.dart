import 'dart:convert';
import 'package:dio/dio.dart';
import '../constants/api_urls.dart';
import '../utilities/globals.dart';
import 'encryption_service.dart';

class ApiService {
  static final _dio = getIt.get<Dio>();
  static final _encryptionService = getIt.get<EncryptionService>();

  /// Endpoints that should not have encrypted data.
  static const _unencryptedEndpoints = [ApiUrls.login, ApiUrls.keyExchange];
  static const _encryptedEndpoints = [];

  /// Determines if encryption should be applied to the request.
  static bool _shouldEncrypt(String url) {
    !_unencryptedEndpoints.contains(url);
    return _encryptedEndpoints.contains(url);
  }

  /// Encrypts data if needed, wrapping it in {"encrypted_data": cipher_text}.
  static Future<dynamic> _encryptDataIfNeeded(String url, dynamic data) async {
    if (data == null || !_shouldEncrypt(url)) {
      return data;
    }
    final aesKey = await _encryptionService.getAESKey();
    if (aesKey == null) {
      throw Exception('AES key not found');
    }
    print("aesKey: $aesKey");

    final jsonString = jsonEncode(data);
    final encryptedData = await _encryptionService.encryptData(
      jsonString,
      aesKey,
    );

    print("encryptedData: $encryptedData");
    return {'encrypted_data': encryptedData};
  }

  /// Decrypts response data if it contains "encrypted_data".
  static Future<Response> _decryptResponse(Response response) async {
    final data = response.data as Map<String, dynamic>?;
    if (data == null || !data.containsKey('encrypted_data')) {
      return response;
    }
    final aesKey = await _encryptionService.getAESKey();
    if (aesKey == null) {
      throw Exception('AES key not found');
    }
    final encryptedData = data['encrypted_data'] as String;
    final decryptedData = await _encryptionService.decryptData(
      encryptedData,
      aesKey,
    );
    response.data = jsonDecode(decryptedData);
    return response;
  }

  static Future<Response> get({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    final response = await _dio.get(
      url,
      queryParameters: queryParameters,
      options: options ?? _buildOptions(authToken, headers),
    );
    return await _decryptResponse(response);
  }

  static Future<Response> post({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    final encryptedData = await _encryptDataIfNeeded(url, data);
    final response = await _dio.post(
      url,
      queryParameters: queryParameters,
      options: options ?? _buildOptions(authToken, headers, data),
      data: encryptedData,
    );
    return await _decryptResponse(response);
  }

  static Future<Response> put({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    final encryptedData = await _encryptDataIfNeeded(url, data);
    final response = await _dio.put(
      url,
      queryParameters: queryParameters,
      options: options ?? _buildOptions(authToken, headers, data),
      data: encryptedData,
    );
    return await _decryptResponse(response);
  }

  static Future<Response> patch({
    required String url,
    dynamic data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    final encryptedData = await _encryptDataIfNeeded(url, data);
    final response = await _dio.patch(
      url,
      queryParameters: queryParameters,
      options: options ?? _buildOptions(authToken, headers, data),
      data: encryptedData,
    );
    return await _decryptResponse(response);
  }

  static Future<Response> delete({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    Options? options,
    String? authToken,
  }) async {
    final response = await _dio.delete(
      url,
      queryParameters: queryParameters,
      options: options ?? _buildOptions(authToken, headers),
    );
    return await _decryptResponse(response);
  }

  static Options _buildOptions(
    String? authToken,
    Map<String, dynamic>? headers, [
    dynamic data,
  ]) {
    return Options(
      contentType:
          (data == null)
              ? null
              : (data is FormData)
              ? 'multipart/form-data'
              : 'application/json',
      headers:
          (authToken != null)
              ? {
                'Accept': 'application/json',
                'Authorization': 'Bearer $authToken',
                if (headers != null) ...headers,
              }
              : {'Accept': 'application/json', if (headers != null) ...headers},
    );
  }
}
