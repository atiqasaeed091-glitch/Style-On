import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

class DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const DashboardBottomNav({
    super.key,
    this.currentIndex = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CurvedNavigationBar(
      index: currentIndex,
      height: 60.0,
      items: <Widget>[
        Icon(
          currentIndex == 0 ? Icons.home : Icons.home_outlined,
          size: 30,
          color: Colors.white,
        ),
        Icon(
          currentIndex == 1 ? Icons.chat_bubble : Icons.chat_bubble_outline,
          size: 30,
          color: Colors.white,
        ),
        Icon(
          currentIndex == 2 ? Icons.bookmark : Icons.bookmark_border,
          size: 30,
          color: Colors.white,
        ),
        Icon(
          currentIndex == 3 ? Icons.person : Icons.person_outline,
          size: 30,
          color: Colors.white,
        ),
      ],
      color: Colors.black,
      buttonBackgroundColor: const Color(0xFFB8296D),
      backgroundColor: Colors.transparent,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 400),
      onTap: onTap,
      letIndexChange: (index) => true,
    );
  }
}
