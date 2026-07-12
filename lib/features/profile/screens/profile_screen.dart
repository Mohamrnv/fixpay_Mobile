import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditMode = false;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final isWorker = auth.role == 'worker';

    final name = user?.name ?? 'User';
    final initials = user?.initials ?? 'FP';

    final fields = [
      {'label': 'NAME', 'value': user?.name ?? ''},
      {'label': 'EMAIL', 'value': user?.email ?? ''},
      {'label': 'PHONE', 'value': user?.phone ?? ''},
      {'label': 'ADDRESS', 'value': user?.address ?? '123 Main St, City'},
      if (isWorker) {'label': 'SSN', 'value': '***-**-5678'},
    ];

    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 24, right: 24, bottom: 16),
            color: AppColors.primaryGreen,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const Text('My Account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              IconButton(
                icon: Icon(_isEditMode ? Icons.check : Icons.edit, color: Colors.white),
                onPressed: () => setState(() => _isEditMode = !_isEditMode),
              ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // Avatar
                  Stack(
                    children: [
                      Container(
                        width: 96, height: 96,
                        decoration: BoxDecoration(
                          color: AppColors.accentGold,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 8)],
                        ),
                        child: Center(child: Text(initials, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: AppColors.primaryGreen))),
                      ),
                      if (_isEditMode)
                        Positioned(
                          right: 0, bottom: 0,
                          child: Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(color: AppColors.primaryGreen, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  if (isWorker)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.primaryGreen, borderRadius: BorderRadius.circular(12)),
                      child: const Text('Verified Professional', style: TextStyle(fontSize: 14, color: Colors.white, fontWeight: FontWeight.w500)),
                    ),
                  const SizedBox(height: 24),
                  // Personal Info
                  const Align(alignment: Alignment.centerLeft, child: Text('Personal Information', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen))),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)]),
                    child: Column(
                      children: [
                        ...fields.map((f) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f['label']!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accentGold)),
                            const SizedBox(height: 4),
                            _isEditMode
                                ? TextField(
                                    controller: TextEditingController(text: f['value']),
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.cardBorder)),
                                    ),
                                  )
                                : Text(f['value']!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.primaryGreen)),
                          ]),
                        )),
                        // Bio
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('BIO', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accentGold)),
                          const SizedBox(height: 4),
                          _isEditMode
                              ? TextField(
                                  maxLines: 3,
                                  controller: TextEditingController(text: user?.bio ?? 'Your bio here...'),
                                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                                )
                              : Text(user?.bio ?? 'No bio set.', style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: AppColors.textSecondary)),
                        ]),
                      ],
                    ),
                  ),
                  // Worker Status
                  if (isWorker) ...[
                    const SizedBox(height: 24),
                    const Align(alignment: Alignment.centerLeft, child: Text('Worker Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen))),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: auth.isVerified ? AppColors.successGreen : AppColors.errorRed),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
                      ),
                      child: Column(children: [
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Row(children: [
                            Icon(Icons.check, color: auth.isVerified ? AppColors.successGreen : AppColors.errorRed),
                            const SizedBox(width: 8),
                            Text('Verification: ${auth.isVerified ? "Verified" : "Unverified"}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryGreen)),
                          ]),
                          if (!auth.isVerified)
                            ElevatedButton(
                              onPressed: () => Navigator.pushNamed(context, '/verification'),
                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed, minimumSize: const Size(100, 36)),
                              child: const Text('Verify Now'),
                            ),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Text('Specialties: ', style: TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
                          GestureDetector(
                            onTap: () => Navigator.pushNamed(context, '/worker-category-select'),
                            child: Text('(${auth.selectedServices.length}) Update Services',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.accentGold)),
                          ),
                        ]),
                      ]),
                    ),
                  ],
                  const SizedBox(height: 32),
                  // Logout
                  SizedBox(
                    width: double.infinity, height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        auth.logout();
                        Navigator.pushNamedAndRemoveUntil(context, '/welcome', (_) => false);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
                      child: const Text('Log Out'),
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
