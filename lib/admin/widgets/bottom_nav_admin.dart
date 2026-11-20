
import 'package:flutter/material.dart';

class BottomNavAdmin extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNavAdmin({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _menu(Icons.home, 0),
          _menu(Icons.assignment_turned_in, 1),
          _menu(Icons.notifications, 2),
          _menu(Icons.account_circle, 3),
        ],
      ),
    );
  }

  Widget _menu(IconData icon, int index) {
    return IconButton(
      onPressed: () => onTap(index),
      icon: Icon(
        icon,
        size: 25,
        color: selectedIndex == index
            ? const Color(0xFF293B95)
            : const Color(0xFF65A9C3),
      ),
    );
  }
}
