import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:get/get.dart';
import 'package:new_app/Homepage.dart';

const apiKey = 'AIzaSyDXMolw-_Bu9tU6EJ0fx9UWnrlUGkmB4F4';
void main() {
  Gemini.init(apiKey: apiKey);
  runApp(const MainApp());
}

final ColorScheme colorScheme = ColorScheme.fromSeed(seedColor: Colors.green);

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: colorScheme),
      home: const HomePage(),
    );
  }
}
