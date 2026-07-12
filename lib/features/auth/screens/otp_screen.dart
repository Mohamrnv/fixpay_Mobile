import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/providers/auth_provider.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _hasError = false;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    _shakeController.dispose();
    super.dispose();
  }

  String get _otpCode => _controllers.map((c) => c.text).join();

  void _handleVerify() async {
    if (_otpCode.length < 6) {
      setState(() => _hasError = true);
      _shakeController.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _hasError = false);
      });
      return;
    }

    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final pendingScreen = args?['pendingScreen'] as String? ?? '/home';
    final type = args?['type'] as String?;

    final auth = context.read<AuthProvider>();

    if (type == 'forgot-password') {
      // For forgot password, go to new password screen
      Navigator.pushReplacementNamed(context, '/new-password', arguments: {
        'otp': _otpCode,
        'email': args?['email'],
      });
      return;
    }

    final success = await auth.confirmEmail(_otpCode);
    if (!mounted) return;

    if (success) {
      Navigator.pushNamedAndRemoveUntil(context, pendingScreen, (_) => false);
    } else {
      setState(() => _hasError = true);
      _shakeController.forward(from: 0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Invalid code'), backgroundColor: AppColors.errorRed),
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
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 24, right: 24, bottom: 24,
            ),
            color: AppColors.primaryGreen,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(text: 'FIX', style: TextStyle(color: Colors.white)),
                      TextSpan(text: 'PAY', style: TextStyle(color: AppColors.accentGold)),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Verify your account',
                      style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                  const SizedBox(height: 8),
                  const Text('We sent a code to your email',
                      style: TextStyle(fontSize: 18, color: AppColors.primaryGreen)),
                  const SizedBox(height: 32),
                  const Text('Enter 6-digit code',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primaryGreen)),
                  const SizedBox(height: 16),
                  // OTP Input
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(6, (index) {
                      return SizedBox(
                        width: 48,
                        height: 56,
                        child: TextFormField(
                          controller: _controllers[index],
                          focusNode: _focusNodes[index],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryGreen,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.zero,
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: _hasError ? AppColors.errorRed : const Color(0xFFC5C1B6),
                                width: 2,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: _hasError ? AppColors.errorRed : const Color(0xFFC5C1B6),
                                width: 2,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: _hasError ? AppColors.errorRed : AppColors.primaryGreen,
                                width: 2,
                              ),
                            ),
                          ),
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          onChanged: (value) {
                            if (_hasError) setState(() => _hasError = false);
                            if (value.isNotEmpty && index < 5) {
                              _focusNodes[index + 1].requestFocus();
                            }
                            if (value.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                  if (_hasError)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('⚠ Please enter a valid 6-digit code',
                          style: TextStyle(color: AppColors.errorRed, fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleVerify,
                      child: isLoading
                          ? const SizedBox(width: 20, height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Text('Verify Code'),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Didn't receive the code? ",
                            style: TextStyle(fontSize: 14, color: AppColors.primaryGreen)),
                        GestureDetector(
                          onTap: () => context.read<AuthProvider>().confirmEmail('resend'),
                          child: const Text('Resend',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accentGold,
                              )),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
