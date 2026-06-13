import 'comic.dart';

class HistoryRecord {
  final Comic comic;
  final String? chapterName;

  HistoryRecord({required this.comic, this.chapterName});

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    return HistoryRecord(
      comic: Comic.fromJson(json['comic']),
      chapterName: json['chapterName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'comic': {
        '_id': comic.sId,
        'name': comic.name,
        'slug': comic.slug,
        'thumb_url': comic.thumbUrl,
      },
      'chapterName': chapterName,
    };
  }
}