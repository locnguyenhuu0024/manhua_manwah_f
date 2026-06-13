// lib/screens/category_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/category_provider.dart';
import '../widgets/comic_card.dart';
import 'comic_detail_screen.dart';

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedSlug = ref.watch(selectedCategorySlugProvider);
    final comicsAsync = ref.watch(comicsByCategoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thể Loại', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 1. Thanh cuộn ngang hiển thị các Thể Loại (Chips)
          categoriesAsync.when(
            data: (categories) {
              // Auto-select thể loại đầu tiên nếu chưa chọn gì
              if (selectedSlug == null && categories.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  ref.read(selectedCategorySlugProvider.notifier).state = categories.first.slug;
                });
              }

              return SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final isSelected = category.slug == selectedSlug;

                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(category.name),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            // Cập nhật slug mới khi người dùng bấm
                            ref.read(selectedCategorySlugProvider.notifier).state = category.slug;
                          }
                        },
                        selectedColor: Colors.deepPurpleAccent,
                        backgroundColor: Colors.grey[800],
                      ),
                    );
                  },
                ),
              );
            },
            loading: () => const SizedBox(height: 50, child: Center(child: CircularProgressIndicator())),
            error: (err, stack) => SizedBox(height: 50, child: Center(child: Text('Lỗi tải thể loại'))),
          ),

          const SizedBox(height: 8),

          // 2. Danh sách truyện của thể loại đang được chọn
          Expanded(
            child: selectedSlug == null
                ? const Center(child: Text('Đang tải dữ liệu...'))
                : comicsAsync.when(
              data: (comics) {
                if (comics.isEmpty) {
                  return const Center(child: Text('Không có truyện nào thuộc thể loại này'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(12),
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
              error: (err, stack) => Center(child: Text('Lỗi: $err')),
            ),
          ),
        ],
      ),
    );
  }
}