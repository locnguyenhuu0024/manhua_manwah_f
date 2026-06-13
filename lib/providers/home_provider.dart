// lib/providers/home_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/comic.dart';
import '../repositories/home_repository.dart';

// Provider cung cấp instance của HomeRepository
final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepository();
});

// FutureProvider để tự động xử lý trạng thái (Loading, Success, Error) khi gọi API
final newUpdatedComicsProvider = FutureProvider<List<Comic>>((ref) async {
  final repository = ref.watch(homeRepositoryProvider);
  return repository.getNewUpdatedComics();
});