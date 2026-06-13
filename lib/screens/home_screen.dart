// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_provider.dart';
import '../widgets/comic_card.dart';
import 'comic_detail_screen.dart'; // THÊM IMPORT NÀY

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe provider để lấy danh sách truyện
    final comicsAsyncValue = ref.watch(newUpdatedComicsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Truyện Mới Cập Nhật', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      // Sử dụng .when() của Riverpod để tự động chia 3 trạng thái: Data, Loading, Error
      body: comicsAsyncValue.when(
        data: (comics) {
          if (comics.isEmpty) {
            return const Center(child: Text('Không có dữ liệu'));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Hiển thị 2 cột
              childAspectRatio: 0.65, // Tỷ lệ chiều rộng / chiều cao của thẻ truyện
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: comics.length,
            itemBuilder: (context, index) {
              final comic = comics[index];
              return ComicCard(
                comic: comic,
                onTap: () {
                  // THAY ĐỔI ĐOẠN SNACKBAR THÀNH NAVIGATOR CHUYỂN TRANG
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComicDetailScreen(slug: comic.slug),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
              const SizedBox(height: 16),
              Text('Đã xảy ra lỗi:\n$error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(newUpdatedComicsProvider),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}