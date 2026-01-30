import 'package:flutter/material.dart';

class BookingTabs extends StatelessWidget {
  final int selectedTab;
  final Function(int) onTabSelected;

  const BookingTabs({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTab('Past', 0),
            const SizedBox(width: 25),
            _buildTab('Upcoming', 1),
            const SizedBox(width: 25),
            _buildTab('Completed', 2),
            const SizedBox(width: 25),
            _buildTab('Canceled', 3),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => onTabSelected(index),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? const Color(0xFF8B3A62) : Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 3,
            width: 55,
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF8B3A62) : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}
