// lib/providers/category_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/category_repository.dart';
import '../models/category.dart';
import '../models/comic.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

// Provider lấy danh sách thể loại
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getCategories();
});

// StateProvider lưu giữ slug của Thể loại đang được người dùng chọn
final selectedCategorySlugProvider = StateProvider<String?>((ref) => null);

// Provider lấy truyện theo thể loại được chọn (tự động load lại mỗi khi selectedCategorySlugProvider thay đổi)
final comicsByCategoryProvider = FutureProvider<List<Comic>>((ref) async {
  final slug = ref.watch(selectedCategorySlugProvider);

  // Nếu chưa có slug nào được chọn thì trả về rỗng
  if (slug == null || slug.isEmpty) return [];

  final repository = ref.watch(categoryRepositoryProvider);
  return repository.getComicsByCategory(slug);
});