import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class CategoryDetailsScreen extends StatelessWidget {
  const CategoryDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final category = ModalRoute.of(context)!.settings.arguments as ServiceCategory;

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
              Expanded(child: Text(ServiceIcons.getCategoryDisplayName(category.header),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: category.services.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: Text('Select the exact service you need:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen)),
                  );
                }
                final service = category.services[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/request-form', arguments: service),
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
                          Icon(ServiceIcons.getIcon(service), size: 24, color: AppColors.primaryGreen),
                          const SizedBox(width: 12),
                          Expanded(child: Text(service, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.primaryGreen))),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.accentGold),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
