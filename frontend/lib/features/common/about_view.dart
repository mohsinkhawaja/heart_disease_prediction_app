import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('About HeartCare', style: AppFonts.navLabel.copyWith(color: Colors.white)),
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
          children: [
            const SizedBox(height: 24),
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite, size: 52, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'HeartCare',
              style: AppFonts.headlineLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'AI-Powered ECG Analysis',
              style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Version 1.0.0',
                style: AppFonts.labelSmall.copyWith(color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 32),
            _buildSection(
              icon: Icons.info_outline,
              title: 'Our Mission',
              content:
                  'HeartCare makes cardiac care accessible to everyone, everywhere. '
                  'We use state-of-the-art AI to analyse ECG images instantly, '
                  'connecting patients with qualified cardiologists regardless of location.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              icon: Icons.science_outlined,
              title: 'The Technology',
              content:
                  'Our AI model is trained on thousands of annotated ECG records and can '
                  'classify cardiac conditions including Myocardial Infarction, History of MI, '
                  'Abnormal Heartbeat, and Normal rhythm with high accuracy. '
                  'All AI results are reviewed by verified cardiologists.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              icon: Icons.shield_outlined,
              title: 'Your Privacy',
              content:
                  'All medical data is encrypted at rest and in transit. '
                  'We comply with HIPAA and GDPR standards. '
                  'Your health information is never sold to third parties.',
            ),
            const SizedBox(height: 16),
            _buildSection(
              icon: Icons.warning_amber_outlined,
              title: 'Medical Disclaimer',
              content:
                  'HeartCare is a decision-support tool and is not a substitute for '
                  'professional medical diagnosis or treatment. Always consult a qualified '
                  'healthcare provider for medical advice.',
              isWarning: true,
            ),
            const SizedBox(height: 32),
            Text(
              '© 2024 HeartCare. All rights reserved.',
              style: AppFonts.bodySmall.copyWith(color: AppColors.textLight),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required String title,
    required String content,
    bool isWarning = false,
  }) {
    final color = isWarning ? AppColors.warning : AppColors.primary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: AppFonts.labelLarge.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            content,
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