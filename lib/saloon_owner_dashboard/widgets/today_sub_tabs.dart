import 'package:flutter/material.dart';

class TodaySubTabs extends StatelessWidget {
  final int selectedSubTab;
  final Function(int) onSubTabSelected;

  const TodaySubTabs({
    super.key,
    required this.selectedSubTab,
    required this.onSubTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        children: [
          _buildSubTab('Completed', 0),
          _buildSubTab('Canceled', 1),
        ],
      ),
    );
  }

  Widget _buildSubTab(String title, int index) {
    final isSelected = selectedSubTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => onSubTabSelected(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF8B3A62) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
