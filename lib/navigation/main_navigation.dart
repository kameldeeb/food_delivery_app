import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/myorders_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  List<Widget> get _pages => [
    const RestaurantsScreen(),
    const MyOrdersScreen(),
    const CheckoutScreen(restaurantId: 'default'),
    const ProfileScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      // استخدمنا IndexedStack للحفاظ على مكان التمرير في الصفحات
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      // زر السلة البرتقالي الصغير والأنيق
      floatingActionButton: SizedBox(
        height: 54, 
        width: 54,
        child: FloatingActionButton(
          onPressed: () => setState(() => _currentIndex = 2),
          backgroundColor: Colors.orange[800], 
          elevation: 4, 
          shape: const CircleBorder(),
          child: const Icon(Icons.local_mall_rounded, color: Colors.white, size: 24), 
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      bottomNavigationBar: BottomAppBar(
        color: const Color(0xFFFFF8F2),
        shape: const CircularNotchedRectangle(),
        notchMargin: 6.0, 
        elevation: 15,
        clipBehavior: Clip.antiAlias, 
        child: Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.explore_rounded),
              _buildNavItem(1, Icons.assignment_rounded),
              const SizedBox(width: 40), 
              _buildNavItem(3, Icons.person_2_rounded),
              _buildNavItem(4, Icons.auto_awesome_motion_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon) {
    bool isSelected = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Icon(
          icon,
          color: isSelected ? Colors.orange[900] : Colors.orange[200], 
          size: isSelected ? 28 : 24, 
        ),
      ),
    );
  }
}