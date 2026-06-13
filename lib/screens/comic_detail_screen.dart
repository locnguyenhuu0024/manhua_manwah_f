import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/api_constants.dart';
import '../providers/comic_provider.dart';
import 'reading_screen.dart';
import '../providers/history_provider.dart';
import '../models/comic.dart';

class ComicDetailScreen extends ConsumerWidget {
  final String slug;

  const ComicDetailScreen({super.key, required this.slug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Gọi Provider với tham số slug
    final comicDetailAsyncValue = ref.watch(comicDetailProvider(slug));
    
    // Lấy lịch sử để hiển thị nút Đọc tiếp
    final historyList = ref.watch(historyProvider);
    final historyIndex = historyList.indexWhere((record) => record.comic.slug == slug);
    final hasHistory = historyIndex != -1;
    final historyChapterName = hasHistory ? historyList[historyIndex].chapterName : null;

    return Scaffold(
      body: comicDetailAsyncValue.when(
        data: (comicDetail) {
          final String fullImageUrl = '${ApiConstants.imageUrl}/${comicDetail.thumbUrl}';

          return CustomScrollView(
            slivers: [
              // Header ảnh bìa lớn
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    comicDetail.name,
                    style: const TextStyle(fontSize: 16, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: CachedNetworkImage(
                    imageUrl: fullImageUrl,
                    fit: BoxFit.cover,
                    color: Colors.black.withOpacity(0.4),
                    colorBlendMode: BlendMode.darken,
                  ),
                ),
              ),
              // Phần thông tin chi tiết
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tác giả: ${comicDetail.author.join(", ")}', style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text('Trạng thái: ${comicDetail.status}', style: const TextStyle(fontSize: 16, color: Colors.greenAccent)),
                      const SizedBox(height: 16),
                      const Text('Nội dung:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(comicDetail.content, style: const TextStyle(height: 1.5)),
                      const SizedBox(height: 24),
                      
                      // Nút Đọc từ đầu & Đọc tiếp
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                if (comicDetail.chapters.isNotEmpty) {
                                  // Thường chapter 1 nằm cuối danh sách
                                  final index = comicDetail.chapters.length - 1;
                                  final chapter = comicDetail.chapters[index];
                                  final comicToSave = Comic(
                                    sId: comicDetail.sId,
                                    name: comicDetail.name,
                                    slug: comicDetail.slug,
                                    thumbUrl: comicDetail.thumbUrl,
                                  );
                                  ref.read(historyProvider.notifier).addToHistory(
                                    comicToSave,
                                    chapterName: chapter.chapterName,
                                  );
                                  Navigator.push(context, MaterialPageRoute(
                                    builder: (context) => ReadingScreen(
                                      comic: comicToSave,
                                      chapters: comicDetail.chapters,
                                      initialIndex: index,
                                    ),
                                  ));
                                }
                              },
                              icon: const Icon(Icons.menu_book),
                              label: const Text('Đọc từ đầu'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.black,
                              ),
                            ),
                          ),
                          if (hasHistory && historyChapterName != null) ...[
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  final index = comicDetail.chapters.indexWhere((c) => c.chapterName == historyChapterName);
                                  if (index != -1) {
                                    final comicToSave = Comic(
                                      sId: comicDetail.sId,
                                      name: comicDetail.name,
                                      slug: comicDetail.slug,
                                      thumbUrl: comicDetail.thumbUrl,
                                    );
                                    Navigator.push(context, MaterialPageRoute(
                                      builder: (context) => ReadingScreen(
                                        comic: comicToSave,
                                        chapters: comicDetail.chapters,
                                        initialIndex: index,
                                      ),
                                    ));
                                  }
                                },
                                icon: const Icon(Icons.bookmark),
                                label: Text('Đọc tiếp c.$historyChapterName'),
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      const Text('Danh sách Chapter:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              // Danh sách các Chapter
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final chapter = comicDetail.chapters[index];
                    return ListTile(
                      title: Text('Chapter ${chapter.chapterName}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // 1. LƯU LỊCH SỬ KÈM THEO CHAPTER ĐANG ĐỌC TẠI ĐÂY
                        final comicToSave = Comic(
                          sId: comicDetail.sId,
                          name: comicDetail.name,
                          slug: comicDetail.slug,
                          thumbUrl: comicDetail.thumbUrl,
                        );
                        ref.read(historyProvider.notifier).addToHistory(
                          comicToSave,
                          chapterName: chapter.chapterName, // Ghi nhớ chapter
                        );

                        // 2. CHUYỂN HƯỚNG SANG MÀN HÌNH ĐỌC TRUYỆN

                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) => ReadingScreen(
                            comic: comicToSave,
                            chapters: comicDetail.chapters,// Truyền list chapter vào đây
                            initialIndex: index, // Truyền index của chapter người dùng vừa bấm
                          ),
                        ));
                      },
                    );
                  },
                  childCount: comicDetail.chapters.length,
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Scaffold(
          appBar: AppBar(),
          body: Center(child: Text('Lỗi: $error')),
        ),
      ),
    );
  }
}