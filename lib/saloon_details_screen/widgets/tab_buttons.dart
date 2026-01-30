
import 'package:flutter/material.dart';

class TabButtons extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  const TabButtons({super.key, 
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildTabButton(context, 0, 'About'),
          _buildTabButton(context, 1, 'Service'),
          _buildTabButton(context, 2, 'Package'),
          _buildTabButton(context, 3, 'Review'),
        ],
      ),
    );
  }

  Widget _buildTabButton(BuildContext context, int index, String text) {
    final isSelected = selectedIndex == index;
    return ElevatedButton(
      onPressed: () => onTabSelected(index),
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? const Color(0xFF6D214F) : Colors.white,
        foregroundColor: isSelected ? Colors.white : Colors.black54,
        side: isSelected ? null : const BorderSide(color: Colors.grey),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(text, style: TextStyle(color: isSelected ? Colors.white : Colors.black54)),
    );
  }
}
