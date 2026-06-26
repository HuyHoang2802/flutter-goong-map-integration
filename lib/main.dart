import 'package:flutter/material.dart';
// Import file bạn vừa tạo
import 'goong_map_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Goong Map Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      home: GoongMapScreen(),
    );
  }
}