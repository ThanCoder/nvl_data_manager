import 'package:flutter/material.dart';
import 'package:novl_manager/app/my_app.dart';
import 'package:t_widgets/t_widgets.dart';
import 'package:than_pkg/than_pkg.dart';

void main() async {
  await ThanPkg.instance.init();

  await TWidgets.instance.init(
    defaultImageAssetsPath: 'assets/logo.png',
    getDarkMode: () => false,
  );
  runApp(const MyApp());
}
