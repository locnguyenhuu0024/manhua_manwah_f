// lib/repositories/search_repository.dart
import '../services/api_client.dart';
import '../core/api_constants.dart';
import '../models/comic.dart';

class SearchRepository {
  final ApiClient _apiClient = ApiClient();

  Future<List<Comic>> searchComics(String keyword) async {
    // Nếu từ khóa rỗng thì trả về list trống luôn, không gọi API đỡ tốn tài nguyên
    if (keyword.trim().isEmpty) return [];

    try {
      final response = await _apiClient.get(
        ApiConstants.timKiem,
        queryParameters: {'keyword': keyword},
      );

      if (response['data'] != null && response['data']['items'] != null) {
        final List<dynamic> items = response['data']['items'];
        return items.map((json) => Comic.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm: $e');
    }
  }
}