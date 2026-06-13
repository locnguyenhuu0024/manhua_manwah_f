// lib/providers/comic_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/comic_repository.dart';
import '../models/comic_detail.dart';

final comicRepositoryProvider = Provider<ComicRepository>((ref) {
  return ComicRepository();
});

// Sử dụng FutureProvider.family để truyền tham số (slug) vào provider
final comicDetailProvider = FutureProvider.family<ComicDetail, String>((ref, slug) async {
  final repository = ref.watch(comicRepositoryProvider);
  return repository.getComicDetail(slug);
});