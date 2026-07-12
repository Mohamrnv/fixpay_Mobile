import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fixpay_app/core/constants/app_colors.dart';
import 'package:fixpay_app/providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  bool _idUploaded = false;
  bool _selfieUploaded = false;
  bool _isVerifying = false;

  String? _idImagePath;
  String? _selfiePath;
  final _picker = ImagePicker();

  Future<void> _pickIdImage() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        setState(() {
          _idImagePath = picked.path;
          _idUploaded = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open gallery: $e'), backgroundColor: AppColors.errorRed),
      );
    }
  }

  Future<void> _pickSelfie() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        setState(() {
          _selfiePath = picked.path;
          _selfieUploaded = true;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open camera: $e'), backgroundColor: AppColors.errorRed),
      );
    }
  }

  void _handleVerify() async {
    if (_idImagePath == null || _selfiePath == null) return;
    setState(() => _isVerifying = true);

    final success = await context.read<AuthProvider>().verifyIdentity(
      idImagePath: _idImagePath!,
      selfiePath: _selfiePath!,
    );

    if (!mounted) return;
    setState(() => _isVerifying = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Identity verified successfully!'), backgroundColor: AppColors.successGreen),
      );
      Navigator.pop(context);
    } else {
      final err = context.read<AuthProvider>().error ?? 'Identity verification failed.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryBeige,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 24, right: 24, bottom: 16),
                color: AppColors.primaryGreen,
                child: Row(children: [
                  IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                  const SizedBox(width: 8),
                  const Text('Worker Verification', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                ]),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Complete your profile to accept jobs', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                      const SizedBox(height: 24),
                      // Step 1: ID Document
                      _VerificationStep(
                        stepNumber: 1,
                        title: 'Upload ID Document',
                        description: "Upload a government-issued ID (e.g., Driver's License or Passport).",
                        isCompleted: _idUploaded,
                        buttonLabel: 'Upload ID',
                        buttonIcon: Icons.upload,
                        onUpload: _pickIdImage,
                        onRemove: () => setState(() {
                          _idImagePath = null;
                          _idUploaded = false;
                        }),
                      ),
                      const SizedBox(height: 16),
                      // Step 2: Selfie
                      _VerificationStep(
                        stepNumber: 2,
                        title: 'Take a Selfie',
                        description: 'Take a clear photo of yourself for verification purposes.',
                        isCompleted: _selfieUploaded,
                        buttonLabel: 'Open Camera',
                        buttonIcon: Icons.camera_alt,
                        onUpload: _pickSelfie,
                        onRemove: () => setState(() {
                          _selfiePath = null;
                          _selfieUploaded = false;
                        }),
                      ),
                      const SizedBox(height: 32),
                      // Verify Button
                      SizedBox(
                        width: double.infinity, height: 52,
                        child: ElevatedButton(
                          onPressed: (_idUploaded && _selfieUploaded && !_isVerifying) ? _handleVerify : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: (_idUploaded && _selfieUploaded) ? AppColors.primaryGreen : AppColors.cardBorder,
                            elevation: (_idUploaded && _selfieUploaded) ? 6 : 0,
                          ),
                          child: Text(
                            _isVerifying ? 'Scanning AI...' : (_idUploaded && _selfieUploaded) ? 'Complete Verification' : 'Missing Documents',
                            style: TextStyle(color: (_idUploaded && _selfieUploaded) ? Colors.white : AppColors.textSecondary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Loading overlay
          if (_isVerifying)
            Container(
              color: Colors.white.withValues(alpha: 0.95),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 64, height: 64, child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.primaryGreen)),
                    SizedBox(height: 16),
                    Text('AI Analyzing Identity...', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryGreen)),
                    SizedBox(height: 8),
                    Text('Please wait while we verify your documents.', style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _VerificationStep extends StatelessWidget {
  final int stepNumber;
  final String title;
  final String description;
  final bool isCompleted;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  const _VerificationStep({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onUpload,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isCompleted ? AppColors.successGreen : AppColors.cardBorder, width: isCompleted ? 2 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [
              Icon(Icons.check, size: 20, color: isCompleted ? AppColors.successGreen : AppColors.accentGold),
              const SizedBox(width: 8),
              Text('$stepNumber. $title', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryGreen)),
            ]),
            if (isCompleted)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                child: Text(stepNumber == 1 ? 'Uploaded' : 'Captured', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.successGreen)),
              ),
          ]),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          isCompleted
              ? Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('${stepNumber == 1 ? "Document" : "Selfie"} uploaded successfully.',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.primaryGreen)),
                    GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: AppColors.errorRed, shape: BoxShape.circle),
                        child: const Icon(Icons.delete, size: 16, color: Colors.white),
                      ),
                    ),
                  ]),
                )
              : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onUpload,
                    icon: Icon(buttonIcon),
                    label: Text(buttonLabel),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentGold,
                      foregroundColor: AppColors.primaryGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
