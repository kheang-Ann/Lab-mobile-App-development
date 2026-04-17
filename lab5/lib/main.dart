import 'package:flutter/material.dart';
import 'package:lab5/All_Exercise/ex1.dart';
import 'package:lab5/All_Exercise/ex2.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      //home: Ex1(),
    );
  }
}
