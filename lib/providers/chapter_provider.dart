// lib/providers/chapter_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/chapter_repository.dart';

final chapterRepositoryProvider = Provider<ChapterRepository>((ref) {
  return ChapterRepository();
});

// Truyền URL API của chapter vào để lấy danh sách link ảnh
final chapterImagesProvider = FutureProvider.family<List<String>, String>((ref, chapterApiUrl) async {
  final repository = ref.watch(chapterRepositoryProvider);
  return repository.getChapterImages(chapterApiUrl);
});