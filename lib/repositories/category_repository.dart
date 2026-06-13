// lib/repositories/category_repository.dart
import '../services/api_client.dart';
import '../core/api_constants.dart';
import '../models/category.dart';
import '../models/comic.dart';

class CategoryRepository {
  final ApiClient _apiClient = ApiClient();

  // 1. Hàm lấy danh sách tất cả thể loại
  Future<List<Category>> getCategories() async {
    try {
      final response = await _apiClient.get(ApiConstants.theLoai);
      if (response['data'] != null && response['data']['items'] != null) {
        final List<dynamic> items = response['data']['items'];
        return items.map((json) => Category.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Lỗi khi lấy danh sách thể loại: $e');
    }
  }

  // 2. Hàm lấy danh sách truyện theo 1 thể loại cụ thể (thông qua slug)
  Future<List<Comic>> getComicsByCategory(String slug) async {
    try {
      final response = await _apiClient.get('${ApiConstants.theLoai}/$slug');
      if (response['data'] != null && response['data']['items'] != null) {
        final List<dynamic> items = response['data']['items'];
        return items.map((json) => Comic.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw Exception('Lỗi khi lấy truyện theo thể loại: $e');
    }
  }
}