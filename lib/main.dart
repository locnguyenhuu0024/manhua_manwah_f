// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/root_screen.dart'; // ĐỔI IMPORT TỪ home_screen THÀNH root_screen

void main() {
  // ProviderScope là widget bắt buộc bọc ngoài cùng để dùng Riverpod
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Manhua Manwah F',
      debugShowCheckedModeBanner: false, // Tắt chữ Debug góc phải
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark, // App truyện thường chuộng Dark Mode
        ),
        useMaterial3: true,
      ),
      // Đổi từ HomeScreen() thành RootScreen()
      home: const RootScreen(),
    );
  }
}