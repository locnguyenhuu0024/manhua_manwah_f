// lib/core/api_constants.dart
class ApiConstants {
  // 3 Base URL chính như đã phân tích
  static const String baseUrl = 'https://otruyenapi.com/v1/api';
  static const String cdnUrl = 'https://sv1.otruyencdn.com/v1/api/chapter';
  static const String imageUrl = 'https://img.otruyenapi.com/uploads/comics';

  // Các Endpoints chính
  static const String home = '/home';
  static const String theLoai = '/the-loai';
  static const String danhSach = '/danh-sach';
  static const String truyenTranh = '/truyen-tranh'; // Chi tiết truyện
  static const String timKiem = '/tim-kiem';
}