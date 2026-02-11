import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'dart:developer';
import 'api_endpoints.dart';

class DioClient {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  Future<Response?> requestPOST({
    required String path,
    dynamic body,
    String? token,
    String contentType = Headers.jsonContentType,
  }) async {
    try {
      final headers = {
        'Content-Type': contentType,
      };

      if (token != null && token.isNotEmpty) {
        headers["Authorization"] = "Bearer $token";
      }

      var response = await dio.post(
        path,
        data: body,
        options: Options(headers: headers),
      );

      return response;
    } on DioError catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      throw Exception(ex.message);
    }
  }

  Future<Response?> requestGET({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      var response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: options ??
            Options(
              headers: headers,
              responseType: ResponseType.plain, // 👈 force plain text
            ),
      );

      return response;
    } on DioException catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError: ${ex.message}');
      throw Exception(ex.message);
    }
  }

  final Dio dioMongo = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrlMongo,
      connectTimeout: const Duration(seconds: 30000),
      receiveTimeout: const Duration(seconds: 30000),
    ),
  );

  Future<Response?> requestPOSTMongo({
    required String path,
    dynamic body,
    String? token,
    String contentType = Headers.jsonContentType,
  }) async {
    try {
      // 👇 Print RAW URL
      print("POST URL (raw): ${dioMongo.options.baseUrl}$path");

      final headers = {
        Headers.contentTypeHeader: contentType,
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await dioMongo.post(
        path,
        data: body,
        options: Options(
          headers: headers,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      // 👇 Print FINAL URL (after redirect)
      print("POST URL (final): ${response.realUri}");

      return response;
    } on DioException catch (ex) {
      throw Exception(ex.message);
    }
  }


  Future<Response?> requestGETMongo({
    required String path,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    Options? options,
  }) async {
    try {
      var response = await dioMongo.get(
        path,
        queryParameters: queryParameters,
        options: options ??
            Options(
              headers: headers,
              responseType: ResponseType.plain, // 👈 force plain text
            ),
      );

      return response;
    } on DioException catch (ex) {
      if (ex.type == DioExceptionType.connectionTimeout) {
        throw Exception("Connection Timeout Exception");
      }
      print('dioError: ${ex.message}');
      throw Exception(ex.message);
    }
  }

}
