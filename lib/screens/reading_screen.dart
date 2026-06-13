// // lib/screens/reading_screen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import '../providers/chapter_provider.dart';
//
// class ReadingScreen extends ConsumerWidget {
//   final String chapterApiUrl;
//   final String chapterName;
//
//   const ReadingScreen({
//     super.key,
//     required this.chapterApiUrl,
//     required this.chapterName,
//   });
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final imagesAsyncValue = ref.watch(chapterImagesProvider(chapterApiUrl));
//
//     return Scaffold(
//       backgroundColor: Colors.black, // Màn hình đọc thường có nền đen
//       appBar: AppBar(
//         title: Text('Chapter $chapterName'),
//         backgroundColor: Colors.black,
//         elevation: 0,
//       ),
//       body: imagesAsyncValue.when(
//         data: (images) {
//           if (images.isEmpty) {
//             return const Center(child: Text('Chapter này chưa có ảnh', style: TextStyle(color: Colors.white)));
//           }
//
//           return InteractiveViewer( // Thêm InteractiveViewer để người dùng có thể zoom ảnh
//             minScale: 1.0,
//             maxScale: 3.0,
//             child: ListView.builder(
//               itemCount: images.length,
//               itemBuilder: (context, index) {
//                 return CachedNetworkImage(
//                   imageUrl: images[index],
//                   fit: BoxFit.fitWidth, // Đảm bảo ảnh tràn viền chiều ngang
//                   width: double.infinity,
//                   placeholder: (context, url) => const SizedBox(
//                     height: 400,
//                     child: Center(
//                       child: CircularProgressIndicator(color: Colors.white24),
//                     ),
//                   ),
//                   errorWidget: (context, url, error) => const SizedBox(
//                     height: 400,
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.broken_image, color: Colors.white54, size: 40),
//                           SizedBox(height: 8),
//                           Text('Lỗi tải ảnh', style: TextStyle(color: Colors.white54)),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (error, stack) => Center(
//           child: Text('Lỗi: $error', style: const TextStyle(color: Colors.redAccent)),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/chapter_provider.dart';
import '../models/chapter.dart';
import '../models/comic.dart';
import '../providers/history_provider.dart';
import '../widgets/floating_chapter_nav.dart';

// 1. CHUYỂN TỪ ConsumerWidget SANG ConsumerStatefulWidget ĐỂ QUẢN LÝ TRẠNG THÁI (ẨN/HIỆN THANH NAV)
class ReadingScreen extends ConsumerStatefulWidget {
  final Comic comic;
  final List<Chapter> chapters;
  final int initialIndex;

  const ReadingScreen({
    super.key,
    required this.comic,
    required this.chapters,
    required this.initialIndex,
  });

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  late int currentIndex;
  bool _showControls = true; // Biến điều khiển ẩn/hiện Top/Bottom bar
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  void _goToPrevious() {
    if (currentIndex > 0) {
      setState(() {
        currentIndex--;
        _showControls = false;
      });
      _jumpToTop();
      _saveHistory();
    }
  }

  void _goToNext() {
    if (currentIndex < widget.chapters.length - 1) {
      setState(() {
        currentIndex++;
        _showControls = false;
      });
      _jumpToTop();
      _saveHistory();
    }
  }

  void _jumpToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _saveHistory() {
    ref.read(historyProvider.notifier).addToHistory(
      widget.comic,
      chapterName: widget.chapters[currentIndex].chapterName,
    );
  }

  // Khung chọn nhanh chapter
  void _showChapterList() {
    // Ước tính chiều cao 1 item ListTile là khoảng 56.0
    // Tính toán để hiển thị item hiện tại nằm hơi lùi xuống 1 chút
    final double initialOffset = (currentIndex * 56.0) - 100.0;
    final ScrollController listScrollController = ScrollController(
      initialScrollOffset: initialOffset > 0 ? initialOffset : 0,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return ListView.builder(
          controller: listScrollController,
          itemCount: widget.chapters.length,
          itemBuilder: (context, index) {
            final chapter = widget.chapters[index];
            final isCurrent = index == currentIndex;

            return ListTile(
              // LƯU Ý: Đổi 'chapterName' cho khớp với tên biến trong models/chapter.dart của bạn
              title: Text(
                'Chapter ${chapter.chapterName}',
                style: TextStyle(
                  color: isCurrent ? Colors.amber : Colors.white,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isCurrent ? const Icon(Icons.check, color: Colors.amber) : null,
              onTap: () {
                Navigator.pop(context);
                if (!isCurrent) {
                  setState(() {
                    currentIndex = index;
                    _showControls = false;
                  });
                  _jumpToTop();
                  _saveHistory();
                }
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lấy thông tin chapter đang đọc
    final currentChapter = widget.chapters[currentIndex];

    // LƯU Ý: Đổi 'chapterApiData' và 'chapterName' cho khớp với models/chapter.dart của bạn
    final chapterApiUrl = currentChapter.chapterApiData;
    final chapterName = currentChapter.chapterName;

    // Vẫn giữ nguyên logic gọi Riverpod của bạn
    final imagesAsyncValue = ref.watch(chapterImagesProvider(chapterApiUrl));

    return Scaffold(
      backgroundColor: Colors.black, // Màn hình đọc thường có nền đen
      // PHỤC HỒI LẠI APP BAR ĐỂ LUÔN HIỂN THỊ TÊN CHAPTER NHƯ CŨ
      appBar: AppBar(
        title: Text('Chapter $chapterName', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // LỚP 1: NỘI DUNG TRUYỆN DÙNG CHÍNH CODE CỦA BẠN
          GestureDetector(
            onTap: _toggleControls, // Chạm để ẩn/hiện thanh điều hướng
            child: imagesAsyncValue.when(
              data: (images) {
                if (images.isEmpty) {
                  return const Center(child: Text('Chapter này chưa có ảnh', style: TextStyle(color: Colors.white)));
                }

                return InteractiveViewer( // Giữ nguyên InteractiveViewer của bạn
                  minScale: 1.0,
                  maxScale: 3.0,
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      return CachedNetworkImage( // Giữ nguyên cấu hình ảnh của bạn
                        imageUrl: images[index],
                        fit: BoxFit.fitWidth,
                        width: double.infinity,
                        placeholder: (context, url) => const SizedBox(
                          height: 400,
                          child: Center(
                            child: CircularProgressIndicator(color: Colors.white24),
                          ),
                        ),
                        errorWidget: (context, url, error) => const SizedBox(
                          height: 400,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.broken_image, color: Colors.white54, size: 40),
                                SizedBox(height: 8),
                                Text('Lỗi tải ảnh', style: TextStyle(color: Colors.white54)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Lỗi: $error', style: const TextStyle(color: Colors.redAccent)),
              ),
            ),
          ),

          // LỚP 3: THANH ĐIỀU HƯỚNG LƠ LỬNG BÊN DƯỚI (Floating Nav)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            bottom: _showControls ? 40 : -100, // Cách đáy 40px để lơ lửng
            left: 0,
            right: 0,
            child: FloatingChapterNav(
              onPrevious: currentIndex > 0 ? _goToPrevious : null,
              onNext: currentIndex < widget.chapters.length - 1 ? _goToNext : null,
              onChapterSelect: _showChapterList,
              currentChapterName: 'Chapter $chapterName',
            ),
          ),
        ],
      ),
    );
  }
}