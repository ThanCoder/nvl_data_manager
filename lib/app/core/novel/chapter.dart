import 'package:hb_db/src/core/hb_adapter.dart';

class Chapter {
  final int autoId;
  final int number;
  final String content;
  final DateTime date;
  Chapter({
    this.autoId = 0,
    required this.number,
    required this.content,
    required this.date,
  });

  Chapter copyWith({
    int? autoId,
    int? number,
    String? content,
    DateTime? date,
  }) {
    return Chapter(
      autoId: autoId ?? this.autoId,
      number: number ?? this.number,
      content: content ?? this.content,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'autoId': autoId,
      'number': number,
      'content': content,
      'date': date.millisecondsSinceEpoch,
    };
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      autoId: map['autoId'] as int,
      number: map['number'] as int,
      content: map['content'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
    );
  }
  @override
  String toString() {
    return 'ID: $autoId - Chapter: $number';
  }
}

class ChapterAdapter extends HBAdapter<Chapter> {
  @override
  Chapter fromMap(Map<String, dynamic> map) {
    return Chapter.fromMap(map);
  }

  @override
  int getUniqueFieldId() {
    return 2;
  }

  @override
  Map<String, dynamic> toMap(Chapter value) {
    return value.toMap();
  }
}
