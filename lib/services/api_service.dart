import 'package:dio/dio.dart';
import '../models/post.dart';

/// Service responsible for all network communication.
/// Uses DIO as the HTTP client with a base URL and timeout configuration.
class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  // DIO instance with pre-configured options
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  ApiService() {
    // Add logging interceptor for easier debugging during development
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (log) => print('[DIO] $log'),
      ),
    );
  }

  /// Fetches a list of posts from the API.
  ///
  /// Returns a [List<Post>] on success.
  /// Throws an [ApiException] on network or server errors.
  Future<List<Post>> fetchPosts() async {
    try {
      final response = await _dio.get('/posts');

      // Parse the JSON array into a list of Post objects
      final List<dynamic> data = response.data as List<dynamic>;
      return data
          .map((json) => Post.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      // Convert DIO-specific errors into a readable message
      throw ApiException(_handleDioError(e));
    } catch (e) {
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Maps [DioException] types to human-readable error messages.
  String _handleDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Connection timed out. Please check your internet connection.';
    } else if (e.type == DioExceptionType.badResponse) {
      final statusCode = e.response?.statusCode;
      return 'Server error (HTTP $statusCode). Please try again later.';
    } else if (e.type == DioExceptionType.cancel) {
      return 'Request was cancelled.';
    } else {
      return 'No internet connection. Please check your network settings.';
    }
  }
}

/// Custom exception class for API-related errors.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}