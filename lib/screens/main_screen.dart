// lib/screens/main_screen.dart
import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'home_screen.dart';
import 'belanja_screen.dart';
import 'budget_screen.dart';
import 'stok_screen.dart';
import 'resep_screen.dart';
import 'profil_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _idx = 0;

  final _screens = const [
    HomeScreen(),
    BelanjaScreen(),
    BudgetScreen(),
    StokScreen(),
    ResepScreen(),
    ProfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: BottomNavigationBar(
            currentIndex: _idx,
            onTap: (i) => setState(() => _idx = i),
            elevation: 0,
            backgroundColor: Colors.transparent,
            selectedItemColor: AppColors.green,
            unselectedItemColor: const Color(0xFFC0CFC7),
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 10),
            unselectedLabelStyle: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 10),
            items: [
              _navItem(Icons.home_rounded, Icons.home_outlined, 'Beranda', 0),
              _navItemBadge(Icons.shopping_cart_rounded, Icons.shopping_cart_outlined, 'Belanja', 1, '5'),
              _navItem(Icons.pie_chart_rounded, Icons.pie_chart_outline_rounded, 'Budget', 2),
              _navItemBadge(Icons.inventory_2_rounded, Icons.inventory_2_outlined, 'Stok', 3, '3'),
              _navItem(Icons.restaurant_menu_rounded, Icons.restaurant_menu_outlined, 'Resep', 4),
              _navItem(Icons.person_rounded, Icons.person_outline_rounded, 'Profil', 5),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData active, IconData inactive, String label, int idx) {
    return BottomNavigationBarItem(
      icon: Icon(_idx == idx ? active : inactive),
      label: label,
    );
  }

  BottomNavigationBarItem _navItemBadge(IconData active, IconData inactive, String label, int idx, String badge) {
    return BottomNavigationBarItem(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(_idx == idx ? active : inactive),
          Positioned(
            right: -6, top: -4,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(color: AppColors.red, shape: BoxShape.circle),
              child: Text(badge, style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
      label: label,
    );
  }
}
