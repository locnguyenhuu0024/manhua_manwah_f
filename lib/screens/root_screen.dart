// lib/screens/root_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'category_screen.dart'; // Import màn hình Thể loại
import 'profile_screen.dart'; // Thêm import màn hình Cá nhân (Lịch sử)

// Provider để quản lý chỉ số (index) của Tab đang được chọn
final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class RootScreen extends ConsumerWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lắng nghe sự thay đổi của index
    final currentIndex = ref.watch(bottomNavIndexProvider);

    // Danh sách các màn hình tương ứng với các tab
    // Sử dụng IndexedStack để giữ nguyên trạng thái (state) của các màn hình khi chuyển tab
    final screens = [
      const HomeScreen(),
      const SearchScreen(),
      const CategoryScreen(), // Đã thay thế dòng Center text bằng CategoryScreen
      const ProfileScreen(), // Đã thay thế dòng Center text bằng ProfileScreen
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          // Cập nhật index khi người dùng bấm vào tab
          ref.read(bottomNavIndexProvider.notifier).state = index;
        },
        type: BottomNavigationBarType.fixed, // Đảm bảo hiển thị đủ 4 icon
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.black87,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.search_outlined), activeIcon: Icon(Icons.search), label: 'Tìm kiếm'),
          BottomNavigationBarItem(icon: Icon(Icons.category_outlined), activeIcon: Icon(Icons.category), label: 'Thể loại'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Cá nhân'),
        ],
      ),
    );
  }
}