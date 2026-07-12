import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().role;
    final isCustomer = role == 'customer';
    final title = isCustomer ? 'Service History' : 'Earnings History';

    final items = isCustomer
        ? [
            {'title': 'Fix kitchen power outlet', 'person': 'Tom S.', 'date': 'Oct 15, 2025', 'amount': 150, 'rating': 5, 'icon': Icons.flash_on},
            {'title': 'Unclog main shower drain', 'person': 'Sarah L.', 'date': 'Sep 28, 2025', 'amount': 120, 'rating': 4, 'icon': Icons.water_drop},
          ]
        : [
            {'title': 'Unclog main shower drain', 'person': 'Jane D.', 'date': 'Sep 28, 2025', 'amount': 120, 'rating': 4, 'icon': Icons.water_drop},
            {'title': 'Install new ceiling fan', 'person': 'Tom H.', 'date': 'Oct 1, 2025', 'amount': 160, 'rating': 5, 'icon': Icons.flash_on},
          ];

    final totalEarnings = items.fold<int>(0, (sum, i) => sum + (i['amount'] as int));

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
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: items.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Text(
                      isCustomer
                          ? "You've completed ${items.length} services."
                          : "You've earned a total of \$$totalEarnings.",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen),
                    ),
                  );
                }
                final item = items[index - 1];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Row(children: [
                        Icon(item['icon'] as IconData, size: 32, color: AppColors.primaryGreen),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(item['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                          Text('${isCustomer ? "Worker" : "Customer"}: ${item['person']}', style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                        ]),
                      ]),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(
                          isCustomer ? '-\$${item['amount']}' : '+\$${item['amount']}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: isCustomer ? AppColors.errorRed : AppColors.successGreen),
                        ),
                        Row(children: [
                          const Icon(Icons.star, size: 16, color: AppColors.accentGold),
                          Text('${item['rating']}.0', style: const TextStyle(fontSize: 14, color: AppColors.accentGold)),
                        ]),
                      ]),
                    ]),
                    const SizedBox(height: 8),
                    Align(alignment: Alignment.centerRight, child: Text(item['date'] as String, style: const TextStyle(fontSize: 12, color: AppColors.primaryGreen))),
                  ]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
