import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:fixpay_app/shared/utils/validators.dart';

class NewPasswordScreen extends StatefulWidget {
  const NewPasswordScreen({super.key});
  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newPasswordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final otp = args?['otp'] as String? ?? '';
    final email = args?['email'] as String? ?? '';

    final auth = context.read<AuthProvider>();
    final success = await auth.resetPassword(email, otp, _newPasswordController.text);

    if (!mounted) return;
    if (success) {
      Navigator.pushNamedAndRemoveUntil(context, '/reset-success', (_) => false);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Failed to reset password'), backgroundColor: AppColors.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;
    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 16, left: 24, right: 24, bottom: 24),
            color: AppColors.primaryGreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(text: const TextSpan(style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold), children: [
                  TextSpan(text: 'FIX', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'PAY', style: TextStyle(color: AppColors.accentGold)),
                ])),
                IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Set New Password', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                    const SizedBox(height: 8),
                    const Text('Enter and confirm your new strong password.', style: TextStyle(fontSize: 18, color: AppColors.primaryGreen)),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _newPasswordController,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'New Password (min 8 chars)'),
                      validator: Validators.validatePassword,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'Confirm New Password'),
                      validator: (v) => Validators.validateConfirmPassword(v, _newPasswordController.text),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity, height: 48,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _handleResetPassword,
                        child: isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Text('Reset Password'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Simple success screen after password reset
class ResetSuccessScreen extends StatelessWidget {
  const ResetSuccessScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.flash_on, size: 64, color: AppColors.primaryGreen),
              const SizedBox(height: 24),
              const Text('Password Reset Successful',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
              const SizedBox(height: 16),
              const Text('Your password has been successfully reset.\nPlease log in with your new credentials.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: AppColors.primaryGreen)),
              const SizedBox(height: 32),
              SizedBox(
                width: 200, height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false),
                  child: const Text('Go to Login'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
