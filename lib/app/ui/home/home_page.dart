import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hb_db/hb_db.dart';
import 'package:novl_manager/app/core/novel/novel_hb_db.dart';
import 'package:novl_manager/app/routes.dart';
import 'package:novl_manager/app/ui/detail/detail_screen.dart';
import 'package:t_widgets/internal.dart';
import 'package:t_widgets/t_widgets.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    init();
  }

  final files = [];
  final outDir = Directory('/home/than/Documents');

  void init() async {
    files.clear();

    for (var file in outDir.listSync(followLinks: false)) {
      if (file.isDirectory) continue;
      if (!file.getName().endsWith('.nvl')) continue;
      files.add(file);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Novel Data')),
      body: CustomScrollView(slivers: [_getListWidget()]),
      floatingActionButton: FloatingActionButton(
        onPressed: _showMenu,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget _getListWidget() {
    return SliverList.builder(
      itemCount: files.length,
      itemBuilder: (context, index) => _getListItem(files[index]),
    );
  }

  Widget _getListItem(File file) {
    final savePath = '${file.path}.png';
    return GestureDetector(
      onTap: () =>
          goRoute(context, builder: (context) => DetailScreen(dbFile: file)),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            spacing: 3,
            children: [
              SizedBox(
                width: 120,
                height: 140,
                child: FutureBuilder(
                  future: HBDB.extractCoverToFile(
                    file.path,
                    savePath: savePath,
                  ),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return TLoader.random();
                    }
                    return TImage(source: savePath);
                  },
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(file.getName()),
                  Text('Size: ${file.getSizeLabel()}'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMenu() {
    showTMenuBottomSheet(
      context,
      children: [
        ListTile(
          leading: Icon(Icons.add),
          title: Text('Add Data From Directory'),
          onTap: () {
            Navigator.pop(context);
            _addDirDialog();
          },
        ),
      ],
    );
  }

  void _addDirDialog() {
    showTReanmeDialog(
      context,
      text: '',
      labelText: Text('Novel Folder Path'),
      barrierDismissible: false,
      submitText: 'New Data',
      onSubmit: (text) {
        if (text.isEmpty) return;
        final dir = Directory(text);
        if (!dir.existsSync()) {
          showTMessageDialogError(context, 'Novel Folder Not Exists!');
          return;
        }
        _addDir(dir);
      },
    );
  }

  void _addDir(Directory dir) async {
    try {
      await NovelHBDB.exportHBDB(
        dir,
        exportDir: outDir,
        onProgress: (loaded, total, message) {
          debugPrint(
            'Progress: ${((loaded / total) * 100).toStringAsFixed(2)} - $message',
          );
        },
      );
      debugPrint('Done');
      init();
    } catch (e) {
      if (!mounted) return;
      showTMessageDialogError(context, e.toString());
    }
  }
}
