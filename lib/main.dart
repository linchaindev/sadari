import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SadariApp());
}

class SadariApp extends StatelessWidget {
  const SadariApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '사다리 게임',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const HomeScreen(),
    );
  }
}
