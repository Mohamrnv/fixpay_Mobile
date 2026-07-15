import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';
import 'package:fixpay_app/shared/widgets/bottom_nav_bar.dart';

class WorkerHomeScreen extends StatefulWidget {
  const WorkerHomeScreen({super.key});
  @override
  State<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends State<WorkerHomeScreen> {
  int _navIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchWorkerTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final isVerified = auth.isVerified;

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
                    if (isVerified)
                      _circleBtn(Icons.calendar_today, () => Navigator.pushNamed(context, '/worker-calendar')),
                    const SizedBox(width: 8),
                    _circleBtn(Icons.notifications_outlined, () => _showNotifications(context)),
                    const SizedBox(width: 8),
                    _circleBtn(Icons.person_outline, () => Navigator.pushNamed(context, '/profile')),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVerified ? 'Available Jobs' : 'Verification Required',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryGreen),
                    ),
                    const SizedBox(height: 16),
                    if (!isVerified)
                      _VerificationRequired(onTap: () => Navigator.pushNamed(context, '/verification'))
                    else ...[
                      Text(
                        'Showing tasks matching your specialties.',
                        style: TextStyle(fontSize: 16, color: AppColors.primaryGreen.withValues(alpha: 0.8)),
                      ),
                      const SizedBox(height: 16),
                      if (taskProvider.isLoading)
                        const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator(color: AppColors.primaryGreen)))
                      else if (taskProvider.availableTasks.isEmpty)
                        _EmptyJobs(onTap: () => Navigator.pushNamed(context, '/profile'))
                      else
                        ...taskProvider.availableTasks.map((task) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () {
                              taskProvider.selectTask(task);
                              Navigator.pushNamed(context, '/worker-task-details');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.cardBorder),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(children: [
                                        Container(
                                          width: 40, height: 40,
                                          decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(20)),
                                          child: Icon(ServiceIcons.getIcon(task.service), size: 20, color: AppColors.primaryGreen),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                                          Container(
                                            margin: const EdgeInsets.only(top: 4),
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                            decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(12)),
                                            child: Text(task.service, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                          ),
                                        ]),
                                      ]),
                                      Row(children: [
                                        const Icon(Icons.attach_money, size: 16, color: AppColors.successGreen),
                                        Text('${task.budget.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.successGreen)),
                                      ]),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(task.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 8),
                                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                    Row(children: [
                                      const Icon(Icons.location_on, size: 14, color: AppColors.textSecondary),
                                      const SizedBox(width: 4),
                                      Text(task.location, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                    ]),
                                    Text('Posted ${task.posted ?? 'recently'}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  ]),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () {
                                        taskProvider.selectTask(task);
                                        Navigator.pushNamed(context, '/worker-task-details');
                                      },
                                      style: ElevatedButton.styleFrom(
                                        minimumSize: const Size(0, 40),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                      ),
                                      child: const Text('View Details & Act', style: TextStyle(fontSize: 14)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _navIndex,
        role: 'worker',
        onTap: (index) {
          setState(() => _navIndex = index);
          if (index == 1) Navigator.pushNamed(context, '/worker-assigned');
          if (index == 2) Navigator.pushNamed(context, '/history');
          if (index == 3) Navigator.pushNamed(context, '/profile');
        },
      ),
    );
  }

  Widget _circleBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44, height: 44,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
        child: Icon(icon, size: 20, color: AppColors.primaryGreen),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final taskProvider = context.read<TaskProvider>();
    final tasks = taskProvider.workerAssigned;
    final isVerified = context.read<AuthProvider>().isVerified;
    
    final List<Widget> notifications = [];
    
    if (!isVerified) {
      notifications.add(_NotificationItem(
        message: "Your profile is pending verification. Please complete the verification process.",
        time: 'System',
        type: 'warning',
      ));
    }
    
    for (final task in tasks) {
      if (task.statusType == 'ASSIGNED') {
        notifications.add(_NotificationItem(
          message: "You have been assigned to '${task.title}'.",
          time: 'Recent',
          type: 'success',
        ));
      } else if (task.statusType == 'IN_PROGRESS') {
        notifications.add(_NotificationItem(
          message: "You are currently working on '${task.title}'.",
          time: 'Recent',
          type: 'info',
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
        message: "Welcome to FixPay! We are ready to help you earn.",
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

class _NotificationItem extends StatelessWidget {
  final String message;
  final String time;
  final String type;

  const _NotificationItem({required this.message, required this.time, required this.type});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;

    switch (type) {
      case 'success':
        icon = Icons.check_circle;
        color = AppColors.successGreen;
        break;
      case 'warning':
        icon = Icons.warning_amber_rounded;
        color = AppColors.accentGold;
        break;
      case 'info':
      default:
        icon = Icons.info_outline;
        color = AppColors.primaryGreen;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message, style: const TextStyle(fontSize: 14, color: AppColors.primaryGreen, fontWeight: FontWeight.w500)),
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

class _VerificationRequired extends StatelessWidget {
  final VoidCallback onTap;
  const _VerificationRequired({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.errorRed, style: BorderStyle.solid, width: 2),
      ),
      child: Column(
        children: [
          const Icon(Icons.lock, size: 40, color: AppColors.errorRed),
          const SizedBox(height: 8),
          const Text('Access Restricted', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.errorRed)),
          const SizedBox(height: 4),
          const Text('You must complete the verification process to view and accept tasks.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed, minimumSize: const Size(160, 40)),
            child: const Text('Go to Verification'),
          ),
        ],
      ),
    );
  }
}

class _EmptyJobs extends StatelessWidget {
  final VoidCallback onTap;
  const _EmptyJobs({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.accentGold, style: BorderStyle.solid, width: 2),
      ),
      child: Column(
        children: [
          const Icon(Icons.build, size: 40, color: AppColors.accentGold),
          const SizedBox(height: 8),
          const Text('No jobs available', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
          const SizedBox(height: 4),
          const Text('Check back later or update your profile services.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentGold, foregroundColor: AppColors.primaryGreen, minimumSize: const Size(160, 40)),
            child: const Text('Update Specialties'),
          ),
        ],
      ),
    );
  }
}
