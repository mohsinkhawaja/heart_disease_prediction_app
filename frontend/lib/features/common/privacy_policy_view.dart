import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Privacy Policy', style: AppFonts.navLabel.copyWith(color: Colors.white)),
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
            const SizedBox(height: 24),
            _buildSection('1. Information We Collect',
                'We collect the following information when you use HeartCare:\n\n'
                '• Account information: name, email address, phone number, and role (patient/doctor)\n'
                '• Medical data: ECG images, symptoms, medical history, and doctor notes\n'
                '• Usage data: app usage patterns to improve our service\n'
                '• Device information: device type and operating system for technical support'),
            _buildSection('2. How We Use Your Information',
                'Your information is used to:\n\n'
                '• Provide AI-powered ECG analysis\n'
                '• Connect you with verified cardiologists\n'
                '• Send you notifications about your ECG results\n'
                '• Improve the accuracy of our AI model\n'
                '• Comply with legal and regulatory requirements'),
            _buildSection('3. Data Security',
                'We take data security seriously:\n\n'
                '• All data is encrypted using AES-256 encryption at rest\n'
                '• All data in transit is secured with TLS 1.3\n'
                '• Access to your data is restricted to authorised personnel only\n'
                '• We conduct regular security audits and penetration testing'),
            _buildSection('4. Data Sharing',
                'We do not sell your personal or medical data.\n\n'
                'Your data may be shared with:\n\n'
                '• Assigned cardiologists for ECG review\n'
                '• Cloud infrastructure providers under strict data processing agreements\n'
                '• Regulatory authorities if legally required'),
            _buildSection('5. Your Rights',
                'You have the right to:\n\n'
                '• Access a copy of your personal data\n'
                '• Request correction of inaccurate data\n'
                '• Request deletion of your account and data\n'
                '• Withdraw consent at any time\n\n'
                'To exercise these rights, contact privacy@heartcare.app'),
            _buildSection('6. Data Retention',
                'Medical records are retained for a minimum of 7 years in compliance with healthcare regulations. '
                'You may request deletion of non-medical account data at any time.'),
            _buildSection('7. Contact Us',
                'For privacy-related enquiries:\n\n'
                'Email: privacy@heartcare.app\n'
                'Address: HeartCare, 123 Health Street, Medical City'),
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