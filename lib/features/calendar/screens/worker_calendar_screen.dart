import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';

class WorkerCalendarScreen extends StatelessWidget {
  const WorkerCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().day;
    final taskDays = {5, 12, 20};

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
                    const Text('October 2025', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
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
                      itemCount: 31,
                      itemBuilder: (context, index) {
                        final day = index + 1;
                        final isToday = day == today;
                        final hasTask = taskDays.contains(day);
                        return Container(
                          margin: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isToday ? AppColors.errorRed : hasTask ? const Color(0xFFE8F5E9) : null,
                            borderRadius: BorderRadius.circular(8),
                            border: hasTask && !isToday ? Border.all(color: AppColors.successGreen) : null,
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: (isToday || hasTask) ? FontWeight.bold : FontWeight.normal,
                                color: isToday ? Colors.white : hasTask ? AppColors.successGreen : Colors.grey.shade700,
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
                const Text('Details for Oct 5th (Mock)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)]),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('10:00 AM - Electrician Service', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                        child: const Text('Confirmed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.successGreen)),
                      ),
                    ]),
                    const SizedBox(height: 8),
                    const Text('Install new circuit breaker. Customer: Tom H.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {},
                      child: const Text('View Details', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.accentGold)),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
