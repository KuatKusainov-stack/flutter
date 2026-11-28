import 'package:flutter/material.dart';

void main() {
  String name = "Kayrat Nurtas";
  int age = 40;
  double height = 1.75;
  bool isfamous = true;
  print(name);
  print(age);
  print(height);

  print("I'm $name, and I'm $age yers old. My height is $height m");
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
