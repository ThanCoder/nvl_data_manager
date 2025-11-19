import 'dart:io';

import 'package:flutter/material.dart';
import 'package:than_pkg/than_pkg.dart';

class DetailScreen extends StatelessWidget {
  final File dbFile;
  const DetailScreen({super.key, required this.dbFile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(dbFile.getName())),
      body: Placeholder(),
    );
  }
}
