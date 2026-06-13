import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/api_constants.dart';
import '../models/comic.dart';
import '../providers/history_provider.dart';

class ComicCard extends ConsumerWidget {
  final Comic comic;
  final VoidCallback onTap;
  final String? chapterName; // Thêm trường chapterName để hiển thị trên thẻ

  const ComicCard({
    super.key,
    required this.comic,
    required this.onTap,
    this.chapterName, // Optional, trang chủ không có thì sẽ null
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Nối URL ảnh
    final String fullImageUrl = '${ApiConstants.imageUrl}/${comic.thumbUrl}';

    return GestureDetector(
      onTap: () {
        // TỰ ĐỘNG LƯU LỊCH SỬ KHI BẤM VÀO THẺ TRUYỆN Ở BẤT CỨ ĐÂU
        ref.read(historyProvider.notifier).addToHistory(comic);
        onTap();
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Ảnh bìa
              CachedNetworkImage(
                imageUrl: fullImageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[800],
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[800],
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
              // Lớp phủ Gradient và Text
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.9),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.only(top: 24.0, bottom: 8.0, left: 8.0, right: 8.0),
                  alignment: Alignment.bottomLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comic.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      // HIỂN THỊ CHƯƠNG ĐANG ĐỌC (MÀU XANH)
                      if (chapterName != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Đang đọc: Chap $chapterName',
                          style: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}