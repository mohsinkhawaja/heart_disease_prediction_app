import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  static const _faqs = [
    {
      'q': 'How do I upload an ECG?',
      'a': 'From your Patient Dashboard, tap "Upload ECG". You can take a photo of your ECG printout or select an image from your gallery. Supported formats: JPG, PNG.',
    },
    {
      'q': 'How accurate is the AI analysis?',
      'a': 'Our AI model achieves over 90% accuracy on standard ECG classification. However, all AI results are reviewed by a verified cardiologist before being considered final.',
    },
    {
      'q': 'How long does an ECG review take?',
      'a': 'Urgent cases are typically reviewed within 2 hours. Normal priority cases are reviewed within 24 hours. You will receive a push notification when your review is complete.',
    },
    {
      'q': 'Is my health data secure?',
      'a': 'Yes. All data is encrypted with AES-256. We comply with HIPAA and GDPR. Your data is never shared with or sold to third parties.',
    },
    {
      'q': 'How does doctor approval work?',
      'a': 'When a doctor registers, our admin team verifies their medical credentials and license. Approval typically takes 1–2 business days. Patients are only assigned to verified, approved doctors.',
    },
    {
      'q': 'Can I download my ECG report?',
      'a': 'Yes! After your ECG has been reviewed, you can download a PDF report from the Consultation History section. This report includes AI analysis and doctor notes.',
    },
    {
      'q': 'What do the ECG classifications mean?',
      'a': 'Normal: healthy sinus rhythm. Abnormal Heartbeat: arrhythmia detected. History of MI: signs of a previous heart attack. Myocardial Infarction: signs of an active heart attack — seek emergency care immediately.',
    },
    {
      'q': 'How do I reset my password?',
      'a': 'On the login screen, tap "Forgot Password". Enter your email address and we will send you a 6-digit OTP. Enter the OTP and set your new password.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Help & FAQ', style: AppFonts.navLabel.copyWith(color: Colors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.primary.withValues(alpha: 0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.help_outline, color: AppColors.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Find answers to common questions below.',
                      style: AppFonts.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Frequently Asked Questions',
              style: AppFonts.titleMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ..._faqs.map((faq) => _buildFaqTile(faq['q']!, faq['a']!)),
            const SizedBox(height: 24),
            _buildContactCard(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqTile(String question, String answer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: const Icon(Icons.circle, size: 8, color: AppColors.primary),
        title: Text(
          question,
          style: AppFonts.bodyMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Text(
            answer,
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.support_agent, color: AppColors.info, size: 22),
              const SizedBox(width: 8),
              Text(
                'Still need help?',
                style: AppFonts.labelLarge.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Contact our support team at support@heartcare.app\n'
            'We typically respond within 24 hours.',
            style: AppFonts.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}