import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/core/models/task_models.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class WorkerCalendarScreen extends StatefulWidget {
  const WorkerCalendarScreen({super.key});

  @override
  State<WorkerCalendarScreen> createState() => _WorkerCalendarScreenState();
}

class _WorkerCalendarScreenState extends State<WorkerCalendarScreen> {
  int _selectedDay = DateTime.now().day;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchWorkerAssigned();
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().day;
    final taskProvider = context.watch<TaskProvider>();
    
    // Extract task days for current month/year
    final taskDays = <int>{};
    for (final task in taskProvider.workerAssigned) {
      if (task.time != null) {
        try {
          final date = DateTime.parse(task.time!);
          if (date.month == DateTime.now().month && date.year == DateTime.now().year) {
            taskDays.add(date.day);
          }
        } catch (_) {}
      }
    }

    // Filter tasks for the selected day
    final selectedTasks = taskProvider.workerAssigned.where((task) {
      if (task.time == null) return false;
      try {
        final date = DateTime.parse(task.time!);
        return date.day == _selectedDay &&
            date.month == DateTime.now().month &&
            date.year == DateTime.now().year;
      } catch (_) {
        return false;
      }
    }).toList();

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
              const Text('My Schedule', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Upcoming Appointments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                const SizedBox(height: 16),
                // Calendar Grid
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                  child: Column(children: [
                    Text(
                      '${_getMonthName(DateTime.now().month)} ${DateTime.now().year}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)
                    ),
                    const SizedBox(height: 16),
                    // Day headers
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                          .map((d) => SizedBox(width: 36, child: Center(child: Text(d, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textSecondary)))))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    // Days grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7),
                      itemCount: _getDaysInMonth(DateTime.now().year, DateTime.now().month),
                      itemBuilder: (context, index) {
                        final day = index + 1;
                        final isToday = day == today;
                        final isSelected = day == _selectedDay;
                        final hasTask = taskDays.contains(day);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedDay = day;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: isSelected 
                                  ? AppColors.primaryGreen 
                                  : isToday 
                                      ? AppColors.errorRed 
                                      : hasTask 
                                          ? const Color(0xFFE8F5E9) 
                                          : null,
                              borderRadius: BorderRadius.circular(8),
                              border: hasTask && !isToday && !isSelected 
                                  ? Border.all(color: AppColors.successGreen) 
                                  : isSelected && !isToday 
                                      ? Border.all(color: AppColors.primaryGreen) 
                                      : null,
                            ),
                            child: Center(
                              child: Text(
                                '$day',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: (isToday || hasTask || isSelected) ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected 
                                      ? Colors.white 
                                      : isToday 
                                          ? Colors.white 
                                          : hasTask 
                                              ? AppColors.successGreen 
                                              : Colors.grey.shade700,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ]),
                ),
                const SizedBox(height: 24),
                // Task Detail
                Text(
                  'Details for ${_getMonthName(DateTime.now().month)} ${_selectedDay}${_getDaySuffix(_selectedDay)}', 
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)
                ),
                const SizedBox(height: 12),
                if (selectedTasks.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder)),
                    child: const Center(
                      child: Text(
                        'No appointments scheduled for this day.',
                        style: TextStyle(fontSize: 14, color: AppColors.textSecondary)
                      )
                    ),
                  )
                else
                  ...selectedTasks.map((task) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white, 
                          borderRadius: BorderRadius.circular(16), 
                          border: Border.all(color: AppColors.cardBorder),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)]
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Text(
                              task.title, 
                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: task.statusType == 'ASSIGNED' ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0), 
                                borderRadius: BorderRadius.circular(12)
                              ),
                              child: Text(
                                task.status, 
                                style: TextStyle(
                                  fontSize: 12, 
                                  fontWeight: FontWeight.w600, 
                                  color: task.statusType == 'ASSIGNED' ? AppColors.successGreen : AppColors.offeredText
                                )
                              ),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          Text(
                            '${task.description}\nCustomer: ${task.customerName ?? "Unknown"}', 
                            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              taskProvider.selectTask(task);
                              Navigator.pushNamed(context, '/worker-task-details');
                            },
                            child: const Text('View Details', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.accentGold)),
                          ),
                        ]),
                      )),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _getDaySuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    switch (day % 10) {
      case 1: return 'st';
      case 2: return 'nd';
      case 3: return 'rd';
      default: return 'th';
    }
  }
}
