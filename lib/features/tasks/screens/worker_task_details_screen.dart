import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/task_provider.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class WorkerTaskDetailsScreen extends StatefulWidget {
  const WorkerTaskDetailsScreen({super.key});
  @override
  State<WorkerTaskDetailsScreen> createState() => _WorkerTaskDetailsScreenState();
}

class _WorkerTaskDetailsScreenState extends State<WorkerTaskDetailsScreen> {
  String _taskStatus = 'Pending Acceptance';

  @override
  Widget build(BuildContext context) {
    final task = context.watch<TaskProvider>().selectedTask;
    if (task == null) return const Scaffold(body: Center(child: Text('No task selected')));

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
              const Text('Task Details', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Task Info Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(24)),
                            child: Icon(ServiceIcons.getIcon(task.service), size: 24, color: AppColors.primaryGreen),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(task.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primaryGreen)),
                            Text(task.service, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.primaryGreen)),
                          ])),
                        ]),
                        const Divider(height: 24, color: AppColors.secondaryBeige),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [
                            const Icon(Icons.attach_money, size: 20, color: AppColors.successGreen),
                            Text('${task.budget.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppColors.successGreen)),
                          ]),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: _taskStatus == 'Pending Acceptance' ? Colors.grey.shade400 : AppColors.successGreen, borderRadius: BorderRadius.circular(12)),
                            child: Text(_taskStatus, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ]),
                        const SizedBox(height: 16),
                        const Text('Job Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
                        const SizedBox(height: 8),
                        Text(task.description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        const Text('Location & Timing', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
                        const SizedBox(height: 8),
                        Row(children: [const Icon(Icons.location_on, size: 16, color: AppColors.errorRed), const SizedBox(width: 8), Expanded(child: Text(task.location, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)))]),
                        const SizedBox(height: 4),
                        Row(children: [const Icon(Icons.calendar_today, size: 16, color: Colors.blue), const SizedBox(width: 8), Text('Requested: ${task.time ?? 'N/A'}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))]),
                        const SizedBox(height: 4),
                        Row(children: [const Icon(Icons.access_time, size: 16, color: Colors.blue), const SizedBox(width: 8), Text('Posted ${task.posted ?? 'recently'}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Customer Info
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.cardBorder), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8)]),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Customer Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
                        const SizedBox(height: 12),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [
                            Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(20)),
                                child: const Center(child: Text('SK', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryGreen)))),
                            const SizedBox(width: 12),
                            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text('Sarah K.', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                              Row(children: [Icon(Icons.star, size: 14, color: AppColors.accentGold), Text(' 4.8 Rating', style: TextStyle(fontSize: 12, color: AppColors.accentGold))]),
                            ]),
                          ]),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/chat'),
                            icon: const Icon(Icons.chat_bubble_outline, size: 16),
                            label: const Text('Message'),
                            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 36), padding: const EdgeInsets.symmetric(horizontal: 12)),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        const Row(children: [Icon(Icons.phone, size: 16, color: AppColors.primaryGreen), SizedBox(width: 8), Text('+1 (555) 777-8888', style: TextStyle(fontSize: 14, color: AppColors.primaryGreen))]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Actions
                  if (_taskStatus == 'Pending Acceptance') ...[
                    const Text('Your Action', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
                    const SizedBox(height: 12),
                    // Propose buttons
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showCounterOfferModal(context, task.budget),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primaryGreen), backgroundColor: AppColors.accentGold, minimumSize: const Size(0, 36)),
                          child: const Text('Counter-Offer', style: TextStyle(fontSize: 12, color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showRescheduleModal(context),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primaryGreen), backgroundColor: AppColors.accentGold, minimumSize: const Size(0, 36)),
                          child: const Text('Reschedule', style: TextStyle(fontSize: 12, color: AppColors.primaryGreen, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(width: double.infinity, height: 48,
                        child: ElevatedButton(
                          onPressed: () => setState(() => _taskStatus = 'Accepted'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.successGreen),
                          child: Text('Accept (\$${task.budget.toInt()})'),
                        )),
                    const SizedBox(height: 8),
                    SizedBox(width: double.infinity, height: 48,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.errorRed, width: 2), foregroundColor: AppColors.errorRed),
                          child: const Text('Decline Job'),
                        )),
                  ] else ...[
                    const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
                    const SizedBox(height: 12),
                    Row(children: [
                      _StatusBtn(label: 'Accepted', isActive: _taskStatus == 'Accepted', onTap: () => setState(() => _taskStatus = 'Accepted')),
                      const SizedBox(width: 8),
                      _StatusBtn(label: 'Start Job', isActive: _taskStatus == 'In Progress', onTap: () => setState(() => _taskStatus = 'In Progress')),
                      const SizedBox(width: 8),
                      _StatusBtn(label: 'Complete', isActive: _taskStatus == 'Completed', onTap: () => setState(() => _taskStatus = 'Completed')),
                    ]),
                    const SizedBox(height: 12),
                    Center(child: Text('Current Status: $_taskStatus', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primaryGreen))),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCounterOfferModal(BuildContext context, double originalBudget) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Propose New Price', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
            const SizedBox(height: 8),
            RichText(text: TextSpan(style: const TextStyle(fontSize: 14, color: AppColors.textSecondary), children: [
              const TextSpan(text: "The customer's current budget is "),
              TextSpan(text: '\$${originalBudget.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.errorRed)),
              const TextSpan(text: '. Enter the amount you require.'),
            ])),
            const SizedBox(height: 16),
            const Text('Your Counter-Offer', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
            const SizedBox(height: 4),
            TextField(
              controller: controller, autofocus: true, keyboardType: TextInputType.number,
              decoration: InputDecoration(hintText: 'Enter amount > \$${originalBudget.toInt()}', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.primaryGreen))),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.accentGold)), child: const Text('Cancel'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Counter-offer sent!'), backgroundColor: AppColors.successGreen)); }, child: const Text('Send'))),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showRescheduleModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Propose New Time', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
          const SizedBox(height: 8),
          const Text('Propose a better date and time for you.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          const Text('This feature will use native date/time pickers in production.', style: TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(ctx), style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.accentGold)), child: const Text('Cancel'))),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton(onPressed: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reschedule proposed!'), backgroundColor: AppColors.successGreen)); }, child: const Text('Send'))),
          ]),
        ]),
      ),
    );
  }
}

class _StatusBtn extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _StatusBtn({required this.label, required this.isActive, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isActive ? AppColors.primaryGreen : Colors.grey.shade300),
          ),
          child: Center(child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isActive ? Colors.white : Colors.grey.shade600))),
        ),
      ),
    );
  }
}
