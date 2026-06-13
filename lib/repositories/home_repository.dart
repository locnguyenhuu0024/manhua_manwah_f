// lib/repositories/home_repository.dart
import '../services/api_client.dart';
import '../core/api_constants.dart';
import '../models/comic.dart';

class HomeRepository {
  final ApiClient _apiClient = ApiClient();

  // Hàm lấy danh sách truyện mới cập nhật từ trang chủ
  Future<List<Comic>> getNewUpdatedComics() async {
    try {
      final response = await _apiClient.get(ApiConstants.home);

      // Cấu trúc trả về của OTruyen API thường nằm trong data -> items
      if (response['data'] != null && response['data']['items'] != null) {
        final List<dynamic> items = response['data']['items'];
        return items.map((json) => Comic.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách truyện: $e');
    }
  }
}