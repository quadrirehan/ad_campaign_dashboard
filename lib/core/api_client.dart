import 'package:dio/dio.dart';

class ApiClient {
  // We use a singleton pattern here so the whole app shares one connection
  static final ApiClient _instance = ApiClient._internal();
  late final Dio dio;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        // This is the Mock API Base URL from the specification document
        baseUrl:
            'https://e5eb0d84-2b7e-4c32-98b9-233668b4e189.mock.pstmn.io/v1',
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // This helps us see network errors in the VS Code terminal
    dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      responseBody: true,
      error: true,
    ));
  }
}
