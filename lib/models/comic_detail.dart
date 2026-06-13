// lib/models/comic_detail.dart
import 'chapter.dart';

class ComicDetail {
  final String sId;
  final String name;
  final String slug;
  final String thumbUrl;
  final String content; // Mô tả truyện (HTML hoặc Text)
  final String status;
  final List<String> author;
  final List<Chapter> chapters;

  ComicDetail({
    required this.sId,
    required this.name,
    required this.slug,
    required this.thumbUrl,
    required this.content,
    required this.status,
    required this.author,
    required this.chapters,
  });

  factory ComicDetail.fromJson(Map<String, dynamic> json) {
    // API OTruyen trả về item chứa thông tin và mảng chapters
    final item = json['item'];

    // Parse danh sách chapter từ server_data
    List<Chapter> parsedChapters = [];
    if (item['chapters'] != null && (item['chapters'] as List).isNotEmpty) {
      // Thường lấy data từ server đầu tiên (index 0)
      final serverData = item['chapters'][0]['server_data'] as List;
      parsedChapters = serverData.map((e) => Chapter.fromJson(e)).toList();
    }

    return ComicDetail(
      sId: item['_id'] ?? '',
      name: item['name'] ?? '',
      slug: item['slug'] ?? '',
      thumbUrl: item['thumb_url'] ?? '',
      // OTruyen đôi khi trả về thẻ <p> trong content, ta loại bỏ tạm thời bằng hàm replaceAll
      content: (item['content'] ?? '').replaceAll('<p>', '').replaceAll('</p>', ''),
      status: item['status'] ?? 'Đang cập nhật',
      author: List<String>.from(item['author'] ?? ['Đang cập nhật']),
      chapters: parsedChapters,
    );
  }
}