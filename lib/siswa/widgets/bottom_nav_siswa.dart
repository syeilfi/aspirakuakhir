
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTap;

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _menu(Icons.home_rounded, 0),
          _menu(Icons.access_time_filled_rounded, 1),
          _menu(Icons.account_circle_rounded, 2),
        ],
      ),
    );
  }

  Widget _menu(IconData icon, int index) {
    return IconButton(
      onPressed: () => onTap(index),
      icon: Icon(
        icon,
        size: 24,
       color: selectedIndex == index
       ? AppColors.biru
       : AppColors.biruMuda,
      ),
    );
  }
}
