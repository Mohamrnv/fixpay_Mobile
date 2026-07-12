import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/shared/utils/service_icons.dart';

class WorkerCategorySelectScreen extends StatelessWidget {
  const WorkerCategorySelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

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
              const Text('Select Services', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Choose skills by category', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  const SizedBox(height: 24),
                  ...ServiceIcons.allCategories.map((category) => Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.header, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8, runSpacing: 8,
                          children: category.services.map((service) {
                            final isSelected = auth.selectedServices.contains(service);
                            return GestureDetector(
                              onTap: () => auth.toggleService(service),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primaryGreen : AppColors.accentGold,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: isSelected ? AppColors.primaryGreen : AppColors.accentGold, width: 2),
                                  boxShadow: isSelected ? [BoxShadow(color: AppColors.primaryGreen.withValues(alpha: 0.3), blurRadius: 4)] : [],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(ServiceIcons.getIcon(service), size: 16, color: isSelected ? Colors.white : AppColors.primaryGreen),
                                    const SizedBox(width: 4),
                                    Text(service, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.primaryGreen)),
                                    if (isSelected) ...[const SizedBox(width: 4), const Icon(Icons.check, size: 14, color: AppColors.accentGold)],
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  )),
                  // Selected Skills Summary
                  const SizedBox(height: 16),
                  Text('Selected Skills (${auth.selectedServices.length})', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  const SizedBox(height: 12),
                  if (auth.selectedServices.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.cardBorder)),
                      child: Wrap(
                        spacing: 8, runSpacing: 8,
                        children: auth.selectedServices.map((s) => GestureDetector(
                          onTap: () => auth.toggleService(s),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.accentGold, borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(s, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primaryGreen)),
                                const SizedBox(width: 4),
                                const Text('✕', style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        )).toList(),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    auth.selectedServices.isEmpty
                        ? '⚠ Select at least one service to complete registration.'
                        : '✓ ${auth.selectedServices.length} services selected.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: auth.selectedServices.isEmpty ? AppColors.errorRed : AppColors.successGreen),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: auth.selectedServices.isEmpty ? null : () {
                        Navigator.pushNamedAndRemoveUntil(context, '/worker-home', (_) => false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: auth.selectedServices.isEmpty ? AppColors.cardBorder : AppColors.primaryGreen,
                      ),
                      child: const Text('Complete Registration'),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
