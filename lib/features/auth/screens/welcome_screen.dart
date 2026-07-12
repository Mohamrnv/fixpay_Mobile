import 'package:flutter/material.dart';
import 'dart:math';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Stack(
        children: [
          // Floating animated icons background
          ...List.generate(5, (index) {
            final icons = [
              Icons.flash_on,
              Icons.build,
              Icons.carpenter,
              Icons.water_drop,
              Icons.palette,
            ];
            final positions = [
              const Offset(0.15, 0.10),
              const Offset(0.80, 0.60),
              const Offset(0.05, 0.35),
              const Offset(0.75, 0.25),
              const Offset(0.70, 0.75),
            ];
            return Positioned(
              left: MediaQuery.of(context).size.width * positions[index].dx,
              top: MediaQuery.of(context).size.height * positions[index].dy,
              child: _FloatingIcon(
                icon: icons[index],
                size: 50.0 + (index * 8),
                duration: Duration(seconds: 15 + index * 3),
              ),
            );
          }),
          // Main content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Spacer(),
                  // Logo
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.build, size: 48, color: AppColors.primaryGreen),
                      const SizedBox(width: 12),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
                          children: [
                            TextSpan(text: 'Fix', style: TextStyle(color: AppColors.primaryGreen)),
                            TextSpan(text: 'Pay', style: TextStyle(color: AppColors.accentGold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Your trusted platform for home services.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const Spacer(),
                  // Buttons
                  ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    child: const Text('Sign In'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pushNamed(context, '/signup'),
                    child: const Text('Create an Account'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      context.read<AuthProvider>().continueAsGuest();
                      Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
                    },
                    child: const Text(
                      'Continue as Guest',
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.w500,
                      ),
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

class _FloatingIcon extends StatefulWidget {
  final IconData icon;
  final double size;
  final Duration duration;

  const _FloatingIcon({
    required this.icon,
    required this.size,
    required this.duration,
  });

  @override
  State<_FloatingIcon> createState() => _FloatingIconState();
}

class _FloatingIconState extends State<_FloatingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final value = _controller.value * 2 * pi;
        return Transform.translate(
          offset: Offset(sin(value) * 20, cos(value) * 30),
          child: Opacity(
            opacity: 0.15,
            child: Icon(
              widget.icon,
              size: widget.size,
              color: AppColors.primaryGreen,
            ),
          ),
        );
      },
    );
  }
}

// WelcomeScreen custom AnimatedBuilder removed as it is provided natively by Flutter.
