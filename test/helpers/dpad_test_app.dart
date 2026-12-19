import 'package:flutter/material.dart';

/// A screen that centres [child], for the D-pad tests.
Widget dpadTestApp(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Widget dpadTestBox({double width = 200, double height = 40}) =>
    SizedBox(width: width, height: height);
