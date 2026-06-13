// lib/repositories/comic_repository.dart
import '../services/api_client.dart';
import '../core/api_constants.dart';
import '../models/comic_detail.dart';

class ComicRepository {
  final ApiClient _apiClient = ApiClient();

  // Truyền slug (ví dụ: "ta-tro-thanh-con-trai-cua-ac-ma") để lấy chi tiết
  Future<ComicDetail> getComicDetail(String slug) async {
    try {
      final response = await _apiClient.get('${ApiConstants.truyenTranh}/$slug');

      if (response['data'] != null) {
        return ComicDetail.fromJson(response['data']);
      }
      throw Exception('Không có dữ liệu chi tiết truyện');
    } catch (e) {
      throw Exception('Lỗi khi lấy chi tiết truyện: $e');
    }
  }
}