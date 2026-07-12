import 'package:flutter/material.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';

class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, left: 24, right: 24, bottom: 12),
            color: AppColors.primaryGreen,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Live Tracking', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
            ]),
          ),
          Expanded(
            child: Stack(
              children: [
                // Mock map grid
                Container(
                  color: const Color(0xFFE3F2FD),
                  child: CustomPaint(painter: _GridPainter(), child: Container()),
                ),
                // Mock route line
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.3,
                  left: MediaQuery.of(context).size.width * 0.4,
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      border: const Border(
                        left: BorderSide(color: Colors.blue, width: 4),
                        bottom: BorderSide(color: Colors.blue, width: 4),
                      ),
                      borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24)),
                      color: Colors.transparent.withValues(alpha: 0),
                    ),
                  ),
                ),
                // Bouncing pin
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 10),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeInOut,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, -value),
                        child: child,
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on, size: 48, color: AppColors.errorRed),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)],
                          ),
                          child: const Text('Worker is 5 mins away',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }
    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
