import 'package:flutter/material.dart';
import '../../core/them/app_color.dart';
import '../../core/utils/responsive.dart';

class BottomNavItem {
  final IconData icon;
  final String label;
  const BottomNavItem({required this.icon, required this.label});
}

const List<BottomNavItem> bottomNavItems = [
  BottomNavItem(icon: Icons.home_outlined, label: 'Home'),
  BottomNavItem(icon: Icons.list_alt_outlined, label: 'Requests'),
  BottomNavItem(icon: Icons.bloodtype_outlined, label: 'Donors'),
  BottomNavItem(icon: Icons.chat_bubble_outline, label: 'Chats'),
  BottomNavItem(icon: Icons.person_outline, label: 'Profile'),
];

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: context.h(8)),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(bottomNavItems.length, (index) {
          final item = bottomNavItems[index];
          final isSelected = index == currentIndex;
          final color = isSelected ? AppColors.primary : AppColors.textHint;

          return InkWell(
            onTap: () => onTap(index),
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: context.w(6), vertical: context.h(4)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(item.icon, color: color, size: context.w(22)),
                  SizedBox(height: context.h(2)),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: color,
                      fontSize: context.sp(10),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}