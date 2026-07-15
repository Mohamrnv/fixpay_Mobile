import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';
import 'package:fixpay_app/shared/widgets/bottom_nav_bar.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});
  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final userName = auth.user?.name.split(' ').first ?? 'Guest';

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              left: 24, right: 24, bottom: 16,
            ),
            color: AppColors.primaryGreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(text: 'FIX', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'PAY', style: TextStyle(color: AppColors.accentGold)),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _HeaderButton(
                      icon: Icons.notifications_outlined,
                      hasNotification: true,
                      onTap: () => _showNotifications(context),
                    ),
                    const SizedBox(width: 8),
                    _HeaderButton(
                      icon: Icons.person_outline,
                      onTap: () => Navigator.pushNamed(context, '/profile'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.darkerBeige,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Good morning ☀️, $userName',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.activeDarkGreen,
                              )),
                          const SizedBox(height: 4),
                          const Text('How can we help you today?',
                              style: TextStyle(fontSize: 16, color: AppColors.primaryGreen)),
                        ],
                      ),
                    ),
                  ),
                  // Active Requests Summary
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Active Requests',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/customer-requests'),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.cardBorder),
                              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(24)),
                                  child: const Icon(Icons.build, color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('View your active requests', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                                      Text('Tap to view status updates.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Browse Categories
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Browse Categories',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.5,
                          ),
                          itemCount: ServiceIcons.allCategories.length,
                          itemBuilder: (context, index) {
                            final category = ServiceIcons.allCategories[index];
                            final displayName = ServiceIcons.getCategoryDisplayName(category.header);
                            return GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/category-details', arguments: category),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primaryGreen,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6, offset: const Offset(0, 4))],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(category.icon, size: 40, color: AppColors.accentGold),
                                    const SizedBox(height: 8),
                                    Text(displayName,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _navIndex,
        role: 'customer',
        onTap: (index) {
          setState(() => _navIndex = index);
          if (index == 1) Navigator.pushNamed(context, '/customer-requests');
          if (index == 2) Navigator.pushNamed(context, '/profile');
        },
        onFabPressed: () {
          final homeRepair = ServiceIcons.allCategories.first;
          Navigator.pushNamed(context, '/category-details', arguments: homeRepair);
        },
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final taskProvider = context.read<TaskProvider>();
    final tasks = taskProvider.customerTasks;
    
    final List<Widget> notifications = [];
    
    for (final task in tasks) {
      if (task.statusType == 'PENDING') {
        notifications.add(_NotificationItem(
          message: "You have new or counter offers on '${task.title}'.",
          time: 'Recent',
          type: 'warning',
        ));
      } else if (task.statusType == 'ASSIGNED') {
        notifications.add(_NotificationItem(
          message: "'${task.title}' was assigned to ${task.workerName ?? 'a worker'}.",
          time: 'Recent',
          type: 'success',
        ));
      } else if (task.statusType == 'COMPLETED') {
        notifications.add(_NotificationItem(
          message: "'${task.title}' has been completed.",
          time: 'Recent',
          type: 'success',
        ));
      }
    }
    
    if (notifications.isEmpty) {
      notifications.add(
        const Padding(
          padding: EdgeInsets.all(24.0),
          child: Center(
            child: Text('No new notifications.', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
          ),
        ),
      );
    } else {
      // Add a general welcome notification at the end
      notifications.add(_NotificationItem(
        message: "Welcome to FixPay! We are ready to help you.",
        time: 'System',
        type: 'info',
      ));
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Notifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  IconButton(icon: const Icon(Icons.close, color: AppColors.primaryGreen), onPressed: () => Navigator.pop(context)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: notifications,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final bool hasNotification;
  final VoidCallback onTap;

  const _HeaderButton({required this.icon, this.hasNotification = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Stack(
          children: [
            Center(child: Icon(icon, size: 20, color: AppColors.primaryGreen)),
            if (hasNotification)
              Positioned(
                top: 8, right: 8,
                child: Container(width: 10, height: 10,
                    decoration: BoxDecoration(color: AppColors.errorRed, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2))),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final String message;
  final String time;
  final String type;

  const _NotificationItem({required this.message, required this.time, required this.type});

  @override
  Widget build(BuildContext context) {
    final colors = switch (type) {
      'success' => (const Color(0xFFE8F5E9), AppColors.successGreen, Icons.check),
      'warning' => (AppColors.accentGold, AppColors.activeDarkGreen, Icons.notifications),
      _ => (AppColors.secondaryBeige, AppColors.primaryGreen, Icons.flash_on),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.$2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(colors.$3, size: 20, color: colors.$2),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.activeDarkGreen)),
                const SizedBox(height: 4),
                Text(time, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
