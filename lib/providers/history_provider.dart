import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/comic.dart';
import '../models/history_record.dart';

class HistoryNotifier extends StateNotifier<List<HistoryRecord>> {
  HistoryNotifier() : super([]) {
    _loadHistory();
  }

  // Tải lịch sử từ bộ nhớ cục bộ
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyList = prefs.getStringList('reading_history') ?? [];

    // Parse JSON string về Object HistoryRecord
    state = historyList.map((item) => HistoryRecord.fromJson(jsonDecode(item))).toList();
  }

  // Thêm truyện vào lịch sử (Đẩy lên đầu) kèm chapter đang đọc
  Future<void> addToHistory(Comic comic, {String? chapterName}) async {
    final prefs = await SharedPreferences.getInstance();

    // Tìm xem truyện này đã có trong lịch sử chưa
    final existingIndex = state.indexWhere((record) => record.comic.slug == comic.slug);

    String? finalChapterName = chapterName;

    // Nếu bấm vào truyện ở Trang chủ (không có chapter mới),
    // nhưng truyện đã có trong lịch sử -> Giữ lại chapter cũ đã đọc
    if (chapterName == null && existingIndex != -1) {
      finalChapterName = state[existingIndex].chapterName;
    }

    // Xóa truyện cũ nếu có để đẩy lên đầu
    final newList = state.where((record) => record.comic.slug != comic.slug).toList();

    // Thêm vào đầu danh sách với chapter mới nhất
    newList.insert(0, HistoryRecord(comic: comic, chapterName: finalChapterName));

    // Giới hạn lưu tối đa 50 truyện để nhẹ máy
    if (newList.length > 50) {
      newList.removeLast();
    }

    state = newList;

    // Lưu chuỗi JSON vào máy
    final stringList = newList.map((record) => jsonEncode(record.toJson())).toList();
    await prefs.setStringList('reading_history', stringList);
  }

  // Xóa toàn bộ lịch sử
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('reading_history');
    state = [];
  }
}

// Khởi tạo Provider sử dụng List<HistoryRecord>
final historyProvider = StateNotifierProvider<HistoryNotifier, List<HistoryRecord>>((ref) {
  return HistoryNotifier();
});