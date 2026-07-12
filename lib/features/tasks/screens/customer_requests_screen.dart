import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';

class CustomerRequestsScreen extends StatelessWidget {
  const CustomerRequestsScreen({super.key});

  // Mock data matching React mockup
  static final List<Map<String, dynamic>> _mockRequests = [
    {'id': '1', 'name': 'Plumbing Repair', 'worker': 'Spencer N.', 'time': 'Today, 3:00 PM', 'status': 'Assigned', 'statusType': 'ASSIGNED', 'icon': Icons.water_drop},
    {'id': '2', 'name': 'Electrical Issue', 'worker': 'Awaiting Acceptance', 'time': 'Tomorrow, 10:00 AM', 'status': 'Pending', 'statusType': 'PENDING', 'icon': Icons.flash_on},
  ];

  @override
  Widget build(BuildContext context) {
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
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _mockRequests.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Text('Your current job statuses (${_mockRequests.length}):',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                  );
                }
                final req = _mockRequests[index - 1];
                return _RequestCard(req: req);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final Map<String, dynamic> req;
  const _RequestCard({required this.req});

  Color get _statusBg => switch (req['statusType']) {
    'ASSIGNED' => AppColors.assignedBg,
    'PENDING' => AppColors.pendingBg,
    'CANCELED' => AppColors.canceledBg,
    'OFFERED' => AppColors.offeredBg,
    _ => const Color(0xFFE4E4E4),
  };

  Color get _statusColor => switch (req['statusType']) {
    'ASSIGNED' => AppColors.successGreen,
    'PENDING' => AppColors.pendingText,
    'CANCELED' => AppColors.errorRed,
    'OFFERED' => AppColors.offeredText,
    _ => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    final isAssigned = req['statusType'] == 'ASSIGNED';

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
              Row(children: [
                Icon(req['icon'] as IconData, size: 32, color: AppColors.primaryGreen),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(req['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                  Text('Worker: ${req['worker']}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                ]),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: _statusBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _statusColor)),
                child: Text(req['status'], style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _statusColor)),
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
                Text(req['time'], style: const TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
              ]),
              Row(children: [
                if (req['statusType'] != 'ASSIGNED')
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
                  onPressed: () => Navigator.pushNamed(context, '/chat'),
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
        ],
      ),
    );
  }
}
