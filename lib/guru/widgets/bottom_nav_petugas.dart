
import 'package:flutter/material.dart';

class BottomNavPetugas extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNavPetugas({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const Color biru = Color(0xFF3368A0);
  static const Color biruMuda = Color(0xFF5FA3C7);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: const Color(0xFFFCFAF7),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home_filled, 0),
          _navItem(Icons.assignment_turned_in, 1),
          _navItem(Icons.notifications, 2),
          _navItem(Icons.account_circle, 3),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, int index) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: SizedBox(
        width: 60,
        height: 60,
        child: Icon(
          icon,
          size: index == 0 ? 38 : 32,
          color: selectedIndex == index ? biru : biruMuda,
        ),
      ),
    );
  }
}
