import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';

class TermsOfServiceView extends StatelessWidget {
  const TermsOfServiceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Terms of Service', style: AppFonts.navLabel.copyWith(color: Colors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last updated: January 2024',
              style: AppFonts.bodySmall.copyWith(color: AppColors.textLight),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.warning, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'HeartCare is a decision-support tool. It is NOT a substitute for professional medical advice, diagnosis, or treatment.',
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSection('1. Acceptance of Terms',
                'By using HeartCare, you agree to these Terms of Service. If you do not agree, please do not use the app.'),
            _buildSection('2. Medical Disclaimer',
                'HeartCare provides AI-powered ECG analysis as a clinical decision-support tool only. '
                'Results must always be reviewed by a qualified healthcare professional. '
                'HeartCare is not liable for clinical decisions made based solely on AI analysis.'),
            _buildSection('3. User Responsibilities',
                'As a user of HeartCare, you agree to:\n\n'
                '• Provide accurate and truthful information\n'
                '• Use the platform only for its intended medical purpose\n'
                '• Keep your account credentials confidential\n'
                '• Not attempt to circumvent security measures\n'
                '• Seek emergency medical care immediately if you believe you are experiencing a cardiac emergency'),
            _buildSection('4. Doctor Responsibilities',
                'Registered doctors agree to:\n\n'
                '• Provide timely, professional ECG reviews\n'
                '• Maintain valid medical licensure\n'
                '• Follow applicable medical ethics standards\n'
                '• Not delegate reviews to unqualified personnel'),
            _buildSection('5. Intellectual Property',
                'All content, software, and AI models within HeartCare are the intellectual property of HeartCare. '
                'You may not copy, modify, or distribute any part of the platform without written permission.'),
            _buildSection('6. Limitation of Liability',
                'HeartCare is not liable for:\n\n'
                '• Clinical outcomes resulting from reliance on AI analysis\n'
                '• Service interruptions or data loss beyond our control\n'
                '• Third-party actions or omissions'),
            _buildSection('7. Termination',
                'We reserve the right to suspend or terminate accounts that violate these terms, '
                'engage in fraudulent activity, or misuse medical data.'),
            _buildSection('8. Governing Law',
                'These terms are governed by applicable law. '
                'Disputes shall be resolved through binding arbitration.'),
            _buildSection('9. Contact',
                'For terms-related enquiries: legal@heartcare.app'),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppFonts.titleSmall.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }
}