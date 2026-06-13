import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/history_provider.dart';
import '../widgets/comic_card.dart';
import 'comic_detail_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe danh sách lịch sử đọc
    final historyList = ref.watch(historyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cá nhân', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          // Nút xóa toàn bộ lịch sử
          if (historyList.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Xóa lịch sử'),
                    content: const Text('Bạn có chắc muốn xóa toàn bộ lịch sử đọc truyện không?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                      TextButton(
                        onPressed: () {
                          ref.read(historyProvider.notifier).clearHistory();
                          Navigator.pop(context);
                        },
                        child: const Text('Xóa', style: TextStyle(color: Colors.redAccent)),
                      ),
                    ],
                  ),
                );
              },
            )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Lịch sử đọc truyện',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: historyList.isEmpty
                ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Bạn chưa đọc truyện nào', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
                : GridView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: historyList.length,
              itemBuilder: (context, index) {
                final historyRecord = historyList[index];
                return ComicCard(
                  comic: historyRecord.comic,
                  chapterName: historyRecord.chapterName, // TRUYỀN CHAPTER VÀO ĐỂ HIỂN THỊ TRÊN THẺ
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ComicDetailScreen(slug: historyRecord.comic.slug),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}