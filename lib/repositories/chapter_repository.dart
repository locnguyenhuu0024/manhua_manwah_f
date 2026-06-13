// lib/repositories/chapter_repository.dart
import 'package:dio/dio.dart';

class ChapterRepository {
  final Dio _dio = Dio();

  Future<List<String>> getChapterImages(String chapterApiUrl) async {
    try {
      final response = await _dio.get(chapterApiUrl);

      if (response.statusCode == 200) {
        final data = response.data['data'];
        final domainCdn = data['domain_cdn'];
        final chapterPath = data['item']['chapter_path'];
        final List<dynamic> images = data['item']['chapter_image'];

        // Cấu trúc URL ảnh: domain_cdn / chapter_path / image_file
        return images.map((img) {
          final imageFile = img['image_file'];
          return '$domainCdn/$chapterPath/$imageFile';
        }).toList();
      }
      throw Exception('Lỗi khi tải dữ liệu chapter');
    } catch (e) {
      throw Exception('Lỗi mạng hoặc API: $e');
    }
  }
}