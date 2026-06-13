// lib/providers/search_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/search_repository.dart';
import '../models/comic.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository();
});

// Provider này lưu giữ từ khóa người dùng nhập vào
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider này tự động lắng nghe sự thay đổi của searchQueryProvider
// Mỗi khi searchQuery thay đổi, nó sẽ gọi lại API tìm kiếm
final searchResultsProvider = FutureProvider<List<Comic>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];

  final repository = ref.watch(searchRepositoryProvider);
  return repository.searchComics(query);
});