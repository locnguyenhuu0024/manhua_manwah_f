// lib/models/comic.dart
class Comic {
  final String sId;
  final String name;
  final String slug;
  final String thumbUrl;

  Comic({
    required this.sId,
    required this.name,
    required this.slug,
    required this.thumbUrl,
  });

  // Factory constructor để parse từ JSON API
  factory Comic.fromJson(Map<String, dynamic> json) {
    return Comic(
      sId: json['_id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      // Ảnh trả về thường chỉ là tên file (ví dụ: "anh-bia.jpg")
      // Ta cần nối với Base Image URL khi hiển thị,
      // Hoặc nối luôn ở đây tuỳ cách tiếp cận (Ở đây tôi lấy tên gốc trước)
      thumbUrl: json['thumb_url'] ?? '',
    );
  }
}