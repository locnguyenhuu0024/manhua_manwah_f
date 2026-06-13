// lib/models/chapter.dart
class Chapter {
  final String filename;
  final String chapterName;
  final String chapterTitle;
  // chapterApiData là link chứa danh sách ảnh của chapter này để dùng cho màn hình Đọc truyện sau này
  final String chapterApiData;

  Chapter({
    required this.filename,
    required this.chapterName,
    required this.chapterTitle,
    required this.chapterApiData,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      filename: json['filename'] ?? '',
      chapterName: json['chapter_name'] ?? '',
      chapterTitle: json['chapter_title'] ?? '',
      chapterApiData: json['chapter_api_data'] ?? '',
    );
  }
}