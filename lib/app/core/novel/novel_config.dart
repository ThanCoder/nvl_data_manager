import 'dart:io';

import 'package:hb_db/src/index.dart';

class NovelConfig {
  final int autoId;
  final String title;
  final String author;
  final String translator;
  final String mc;
  final String desc;
  final DateTime date;
  final bool isAdult;
  final bool isCompleted;
  final int readed;
  final List<String> pageUrls;
  NovelConfig({
    this.autoId = 0,
    required this.title,
    required this.author,
    required this.translator,
    required this.mc,
    required this.desc,
    required this.date,
    required this.isAdult,
    required this.isCompleted,
    required this.readed,
    required this.pageUrls,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'autoId': autoId,
      'title': title,
      'author': author,
      'translator': translator,
      'mc': mc,
      'desc': desc,
      'date': date.millisecondsSinceEpoch,
      'isAdult': isAdult,
      'isCompleted': isCompleted,
      'readed': readed,
      'pageUrls': pageUrls,
    };
  }

  factory NovelConfig.fromMap(Map<String, dynamic> map) {
    return NovelConfig(
      autoId: map['autoId'] as int,
      title: map['title'] as String,
      author: map['author'] as String,
      translator: map['translator'] as String,
      mc: map['mc'] as String,
      desc: map['desc'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      isAdult: map['isAdult'] as bool,
      isCompleted: map['isCompleted'] as bool,
      readed: map['readed'] as int,
      pageUrls: List<String>.from((map['pageUrls'] as List<dynamic>)),
    );
  }

  static Future<NovelConfig> fromPath(Directory dir) async {
    final title = dir.path.split('/').last.trim();
    String author = 'UnKnown';
    String mc = 'UnKnown';
    String translator = '';
    String desc = '';
    bool isAdult = false;
    bool isCompleted = false;
    int readed = 0;
    List<String> pageUrls = [];

    final authorFile = File('${dir.path}/author');
    if (authorFile.existsSync()) {
      author = await authorFile.readAsString();
    }
    final mcFile = File('${dir.path}/mc');
    if (mcFile.existsSync()) {
      mc = await mcFile.readAsString();
    }
    final translatorFile = File('${dir.path}/translator');
    if (translatorFile.existsSync()) {
      translator = await translatorFile.readAsString();
    }
    final descFile = File('${dir.path}/content');
    if (descFile.existsSync()) {
      desc = await descFile.readAsString();
    }
    final readedFile = File('${dir.path}/readed');
    if (readedFile.existsSync()) {
      final text = await readedFile.readAsString();
      readed = (text.isEmpty) ? 0 : int.tryParse(text) ?? 0;
    }
    final pageUrlFile = File('${dir.path}/link');
    if (pageUrlFile.existsSync()) {
      final text = await pageUrlFile.readAsString();
      if (text.isNotEmpty) {
        pageUrls = text.split(',');
      }
    }

    final isAdultFile = File('${dir.path}/is-adult');
    final isCompletedFile = File('${dir.path}/is-completed');
    isAdult = isAdultFile.existsSync();
    isCompleted = isCompletedFile.existsSync();

    return NovelConfig(
      title: title,
      author: author,
      translator: translator,
      mc: mc,
      desc: desc,
      date: dir.statSync().modified,
      isAdult: isAdult,
      isCompleted: isCompleted,
      readed: readed,
      pageUrls: pageUrls,
    );
  }
}

class NovelConfigAdapter extends HBAdapter<NovelConfig> {
  @override
  NovelConfig fromMap(Map<String, dynamic> map) {
    return NovelConfig.fromMap(map);
  }

  @override
  int getUniqueFieldId() {
    return 1;
  }

  @override
  Map<String, dynamic> toMap(NovelConfig value) {
    return value.toMap();
  }
}
