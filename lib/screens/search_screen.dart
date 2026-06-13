// lib/screens/search_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/search_provider.dart';
import '../widgets/comic_card.dart';
import 'comic_detail_screen.dart';

// Đổi từ StatelessWidget thành ConsumerWidget để dùng Riverpod
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe từ khóa và kết quả
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResultsAsyncValue = ref.watch(searchResultsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tìm kiếm', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Ô nhập liệu
            TextField(
              autofocus: false,
              textInputAction: TextInputAction.search, // Hiển thị nút "Search" trên bàn phím
              decoration: InputDecoration(
                hintText: 'Nhập tên truyện cần tìm...',
                prefixIcon: const Icon(Icons.search),
                // Nút "X" để xóa nhanh từ khóa
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onSubmitted: (value) {
                // Khi người dùng bấm Enter/Search, ta cập nhật từ khóa vào provider
                ref.read(searchQueryProvider.notifier).state = value;
              },
            ),
            const SizedBox(height: 16),

            // Phần hiển thị nội dung
            Expanded(
              child: searchQuery.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.manage_search, size: 80, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'Nhập từ khóa để bắt đầu',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  ],
                ),
              )
              // .when() tự động xử lý trạng thái đang loading, thành công, hoặc lỗi
                  : searchResultsAsyncValue.when(
                data: (comics) {
                  if (comics.isEmpty) {
                    return const Center(child: Text('Không tìm thấy truyện nào!'));
                  }
                  return GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: comics.length,
                    itemBuilder: (context, index) {
                      final comic = comics[index];
                      return ComicCard(
                        comic: comic,
                        onTap: () {
                          // Bấm vào truyện tìm được -> Chuyển sang trang chi tiết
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
                error: (error, stack) => Center(child: Text('Lỗi: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}