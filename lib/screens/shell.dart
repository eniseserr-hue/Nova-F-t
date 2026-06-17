import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_widgets.dart';
import 'challenges/challenges_screen.dart';
import 'coach/coach_screen.dart';
import 'home/home_screen.dart';
import 'products/products_screen.dart';
import 'progress/progress_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;

  final pages = const [
    HomeScreen(),
    ProgressScreen(),
    CoachScreen(),
    ChallengesScreen(),
    ProductsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            AppHeader(compact: index != 0),
            Expanded(
              child: IndexedStack(index: index, children: pages),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        backgroundColor: AppColors.ink2,
        indicatorColor: Colors.white.withValues(alpha: .08),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.restaurant), selectedIcon: Icon(Icons.restaurant, color: Colors.white), label: 'Planım'),
          NavigationDestination(icon: Icon(Icons.trending_up), selectedIcon: Icon(Icons.trending_up, color: Colors.white), label: 'İlerleme'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble, color: Colors.white), label: 'Nova Koç'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), selectedIcon: Icon(Icons.emoji_events, color: Colors.white), label: 'Meydan'),
          NavigationDestination(icon: Icon(Icons.barcode_reader), selectedIcon: Icon(Icons.barcode_reader, color: Colors.white), label: 'Ürünler'),
        ],
      ),
    );
  }
}
