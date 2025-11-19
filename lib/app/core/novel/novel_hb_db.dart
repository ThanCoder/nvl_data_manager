import 'dart:io';

import 'package:hb_db/hb_db.dart';

import 'chapter.dart';
import 'novel_config.dart';

class NovelHBDB {
  static const String dbType = 'NOVL';

  ///
  /// ### Export DB from Directory
  ///
  static Future<void> exportHBDB(
    Directory dir, {
    required Directory exportDir,
    void Function(int loaded, int total, String message)? onProgress,
  }) async {
    if (!dir.existsSync()) return;
    if (!exportDir.existsSync()) {
      await exportDir.create();
    }
    final db = HBDB.getInstance();

    db.setAdapter<NovelConfig>(NovelConfigAdapter());
    db.setAdapter<Chapter>(ChapterAdapter());

    final title = dir.path.split('/').last.trim();

    final dbFile = File('${exportDir.path}/$title.nvl');
    final dbLockFile = File('${exportDir.path}/$title.nvl.lock');
    if (dbFile.existsSync()) {
      await dbFile.delete();
    }
    if (dbLockFile.existsSync()) {
      await dbLockFile.delete();
    }
    await db.open(
      dbFile.path,
      config: DBConfig.defaultSetting().copyWith(
        localDBLockFile: false,
        type: dbType,
      ),
    );

    // set config
    final novelConfig = await NovelConfig.fromPath(dir);
    await db.add<NovelConfig>(novelConfig);

    final cover = File('${dir.path}/cover.png');
    if (cover.existsSync()) {
      await db.setCover(await cover.readAsBytes());
    }
    List<File> pdfFiles = [];

    final chapterBox = db.getBox<Chapter>();

    // set chapter
    for (var file in dir.listSync(followLinks: false)) {
      if (file.statSync().type != FileSystemEntityType.file) continue;
      // check chapter file
      final name = file.path.split('/').last;
      //  add chapter
      if (int.tryParse(name) != null) {
        final chapterFile = File(file.path);
        final content = await chapterFile.readAsString();
        await chapterBox.add(
          Chapter(
            number: int.parse(name),
            content: content,
            date: DateTime.now(),
          ),
        );
        // print('[Chapter]: Added: $name');
      }
      if (name.endsWith('.pdf')) {
        pdfFiles.add(File(file.path));
      }
    }
    // set pdf file
    if (pdfFiles.isNotEmpty) {
      await db.addMultiFile(pdfFiles, onProgress: onProgress);
      // print('[PDF]: Added Files');
    }
    // set pdf config
    await db.close();
  }

  ///
  /// ### Get Config File
  ///
  static Future<NovelConfig?> readConfig(String dbPath) async {
    final db = HBDB.getInstance();
    await db.open(
      dbPath,
      config: DBConfig.defaultSetting().copyWith(localDBLockFile: false),
    );

    db.setAdapter<NovelConfig>(NovelConfigAdapter());

    final box = db.getBox<NovelConfig>();
    final config = await box.getByid(1);
    // close
    await db.close();

    return config;
  }

  ///
  /// ### Get Chapter File
  ///
  static Future<List<Chapter>> readChapter(String dbPath) async {
    final db = HBDB.getInstance();
    await db.open(
      dbPath,
      config: DBConfig.defaultSetting().copyWith(localDBLockFile: false),
    );

    db.setAdapter<Chapter>(ChapterAdapter());

    final box = db.getBox<Chapter>();
    // close
    await db.close();

    return await box.getAll();
  }

  ///
  /// ### Saves the provided imageData directly to savePath without opening the DB.
  ///
  static Future<bool> extractCoverToFile(
    String dbPath, {
    required String savePath,
    bool override = false,
  }) async {
    return await HBDB.extractCoverToFile(dbPath, savePath: savePath);
  }

  ///
  /// ### Read PDF List
  ///
  static Future<List<DBFEntry>> readPDF(String dbPath) async {
    List<DBFEntry> list = [];
    final entries = await HBDB.readFileEntriesFromDBFile(dbPath);
    for (var entry in entries) {
      if (!entry.name.endsWith('.pdf')) continue;
      list.add(entry);
    }
    return list;
  }

  ///
  /// ### Export HBDB Export Entry File
  ///
  static Future<void> exportFile(
    DBFEntry entry, {
    required String outpath,
    OnDBProgressCallback? onProgress,
  }) async {
    await entry.extract(outpath, onProgress: onProgress);
  }

  ///
  /// ### Check Novel DB File
  ///
  static Future<bool> isDBFile(String dbPath) async {
    return await HBDB.checkDBTypeFromDBFile(dbPath, dbType);
  }
}
