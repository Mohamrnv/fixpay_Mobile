import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/core/models/task_models.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class WorkerAssignedTasksScreen extends StatefulWidget {
  const WorkerAssignedTasksScreen({super.key});

  @override
  State<WorkerAssignedTasksScreen> createState() => _WorkerAssignedTasksScreenState();
}

class _WorkerAssignedTasksScreenState extends State<WorkerAssignedTasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchWorkerAssigned();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.workerAssigned;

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
              const Text('My Current Tasks', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: taskProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
                : tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, size: 64, color: AppColors.primaryGreen.withOpacity(0.4)),
                            const SizedBox(height: 16),
                            const Text('No assigned tasks yet.', style: TextStyle(fontSize: 18, color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(24),
                        itemCount: tasks.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 24),
                              child: Text('Your assigned tasks (${tasks.length}):',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                            );
                          }
                          final task = tasks[index - 1];
                          return _WorkerTaskCard(task: task);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _WorkerTaskCard extends StatelessWidget {
  final TaskModel task;
  const _WorkerTaskCard({required this.task});

  Color get _statusBg => switch (task.statusType) {
    'ASSIGNED' => AppColors.assignedBg,
    'IN_PROGRESS' => AppColors.pendingBg,
    'COMPLETED' => const Color(0xFFE8F5E9),
    _ => const Color(0xFFE4E4E4),
  };

  Color get _statusColor => switch (task.statusType) {
    'ASSIGNED' => AppColors.successGreen,
    'IN_PROGRESS' => AppColors.pendingText,
    'COMPLETED' => AppColors.successGreen,
    _ => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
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
                      Text('Customer: ${task.customerName ?? 'User'}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: _statusBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _statusColor)),
                child: Text(task.status.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: AppColors.primaryGreen),
              const SizedBox(width: 4),
              Expanded(child: Text(task.location, style: const TextStyle(fontSize: 14, color: AppColors.primaryGreen), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(color: AppColors.secondaryBeige),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/chat', arguments: {
                  'userId': task.customerId,
                  'userName': task.customerName ?? 'Customer',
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
                onPressed: () {
                  context.read<TaskProvider>().selectTask(task);
                  Navigator.pushNamed(context, '/worker-task-details');
                },
                icon: const Icon(Icons.visibility, size: 16),
                label: const Text('View Details'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40)),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
