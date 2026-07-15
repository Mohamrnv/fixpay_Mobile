import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/core/models/task_models.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class CustomerRequestsScreen extends StatefulWidget {
  const CustomerRequestsScreen({super.key});

  @override
  State<CustomerRequestsScreen> createState() => _CustomerRequestsScreenState();
}

class _CustomerRequestsScreenState extends State<CustomerRequestsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchCustomerTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.customerTasks;

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 24, right: 24, bottom: 16),
            color: AppColors.primaryGreen,
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const SizedBox(width: 8),
              const Text('Active Requests', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: taskProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
                : tasks.isEmpty
                    ? const Center(child: Text('No active requests found.', style: TextStyle(fontSize: 16, color: AppColors.primaryGreen)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(24),
                        itemCount: tasks.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: Text('Your current job statuses (${tasks.length}):',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                            );
                          }
                          final task = tasks[index - 1];
                          return _RequestCard(task: task);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final TaskModel task;
  const _RequestCard({required this.task});

  Color get _statusBg => switch (task.statusType) {
    'ASSIGNED' => AppColors.assignedBg,
    'OPEN' => const Color(0xFFE3F2FD),
    'PENDING' => AppColors.pendingBg,
    'CANCELED' => AppColors.canceledBg,
    'OFFERED' => AppColors.offeredBg,
    'COMPLETED' => const Color(0xFFE8F5E9),
    _ => const Color(0xFFE4E4E4),
  };

  Color get _statusColor => switch (task.statusType) {
    'ASSIGNED' => AppColors.successGreen,
    'OPEN' => const Color(0xFF1565C0),
    'PENDING' => AppColors.pendingText,
    'CANCELED' => AppColors.errorRed,
    'OFFERED' => AppColors.offeredText,
    'COMPLETED' => AppColors.successGreen,
    _ => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final isAssigned = task.statusType == 'ASSIGNED';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(children: [
                  Icon(ServiceIcons.getIcon(task.service), size: 32, color: AppColors.primaryGreen),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen), overflow: TextOverflow.ellipsis),
                      Text('Worker: ${task.workerName ?? 'Awaiting Acceptance'}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: _statusBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _statusColor)),
                child: Text(task.status, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                const Icon(Icons.calendar_today, size: 16, color: AppColors.primaryGreen),
                const SizedBox(width: 4),
                Text(task.time ?? 'Not scheduled', style: const TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
              ]),
              Row(children: [
                if (task.statusType != 'ASSIGNED')
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.edit, size: 16, color: AppColors.primaryGreen),
                    ),
                  ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: AppColors.errorRed, borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete, size: 16, color: Colors.white),
                  ),
                ),
              ]),
            ],
          ),
          if (isAssigned) ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.secondaryBeige),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/chat', arguments: {
                    'userId': task.workerId,
                    'userName': task.workerName ?? 'Worker',
                  }),
                  icon: const Icon(Icons.chat_bubble_outline, size: 16),
                  label: const Text('Message'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primaryGreen),
                    foregroundColor: AppColors.primaryGreen,
                    minimumSize: const Size(0, 40),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/live-tracking'),
                  icon: const Icon(Icons.location_on, size: 16),
                  label: const Text('Live Tracking'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
                ),
              ),
            ]),
          ],
          // Show "View Offers" button when task is open and may have pending offers
          if (task.statusType == 'OPEN' || task.statusType == 'PENDING') ...[
            const SizedBox(height: 12),
            const Divider(color: AppColors.secondaryBeige),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(
                  context,
                  '/task-offers',
                  arguments: {'taskId': task.id, 'taskTitle': task.title},
                ),
                icon: const Icon(Icons.local_offer_outlined, size: 16),
                label: const Text('View Worker Offers'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primaryGreen),
                  foregroundColor: AppColors.primaryGreen,
                  minimumSize: const Size(0, 40),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
