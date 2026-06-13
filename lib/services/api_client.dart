// lib/services/api_client.dart
import 'package:dio/dio.dart';
import '../core/api_constants.dart';

class ApiClient {
  late final Dio _dio;

  // Singleton pattern để chỉ dùng 1 instance của ApiClient trong toàn app
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        responseType: ResponseType.json,
      ),
    );

    // Thêm Interceptor để tự động in log ra console khi gọi API
    // Giúp bạn dễ dàng debug xem data trả về dạng gì, có lỗi không
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (object) => print('🌐 [API LOG] $object'),
      ),
    );
  }

  // Hàm GET cơ bản
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );

      // Đảm bảo request thành công (Status Code 200)
      if (response.statusCode == 200) {
        return response.data;
      } else {
        throw Exception('Failed to load data. Status code: ${response.statusCode}');
      }
    } on DioException catch (e) {
      print('🔴 [DIO ERROR] ${e.message}');
      throw Exception(_handleDioError(e));
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // Hàm phụ xử lý các lỗi thường gặp của Dio
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timeout';
      case DioExceptionType.badResponse:
        return 'Bad response: ${error.response?.statusCode}';
      case DioExceptionType.connectionError:
        return 'No Internet connection';
      default:
        return 'Network error occurred';
    }
  }
}