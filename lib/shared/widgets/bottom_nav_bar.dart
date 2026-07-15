import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String role;
  final Function(int) onTap;
  final VoidCallback? onFabPressed;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.role,
    required this.onTap,
    this.onFabPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isWorker = role == 'worker';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: isWorker
                      ? [
                          _NavItem(icon: Icons.home, label: 'Jobs', isActive: currentIndex == 0, onTap: () => onTap(0)),
                          _NavItem(icon: Icons.assignment_turned_in, label: 'My Tasks', isActive: currentIndex == 1, onTap: () => onTap(1)),
                          _NavItem(icon: Icons.attach_money, label: 'Earnings', isActive: currentIndex == 2, onTap: () => onTap(2)),
                          _NavItem(icon: Icons.person, label: 'Account', isActive: currentIndex == 3, onTap: () => onTap(3)),
                        ]
                      : [
                        _NavItem(icon: Icons.home, label: 'Home', isActive: currentIndex == 0, onTap: () => onTap(0)),
                        _NavItem(icon: Icons.chat_bubble_outline, label: 'Requests', isActive: currentIndex == 1, onTap: () => onTap(1)),
                        _NavItem(icon: Icons.person, label: 'Account', isActive: currentIndex == 2, onTap: () => onTap(2)),
                      ],
              ),
            ),
            // FAB for customers
            if (!isWorker && onFabPressed != null)
              Positioned(
                bottom: 20,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryGreen.withValues(alpha: 0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onFabPressed,
                        customBorder: const CircleBorder(),
                        child: const Icon(Icons.add, color: Colors.white, size: 32),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24,
                color: isActive ? AppColors.activeDarkGreen : AppColors.primaryGreen),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive ? AppColors.activeDarkGreen : AppColors.primaryGreen,
                )),
          ],
        ),
      ),
    );
  }
}
