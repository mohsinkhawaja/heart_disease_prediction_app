import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_fonts.dart';
import '../../core/services/auth_service.dart';
import '../../routes/app_routes.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Settings', style: AppFonts.navLabel.copyWith(color: Colors.white)),
        backgroundColor: AppColors.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          _buildSectionHeader('Account'),
          _buildTile(
            icon: Icons.lock_outline,
            title: 'Change Password',
            onTap: () => _showChangePasswordDialog(context),
          ),
          _buildTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            trailing: Switch(
              value: true,
              onChanged: (v) {},
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildSectionHeader('Language'),
          _buildLanguagePicker(),
          const SizedBox(height: 16),
          _buildSectionHeader('About'),
          _buildTile(
            icon: Icons.info_outline,
            title: 'About HeartCare',
            onTap: () => Get.toNamed(AppRoutes.about),
          ),
          _buildTile(
            icon: Icons.help_outline,
            title: 'Help & FAQ',
            onTap: () => Get.toNamed(AppRoutes.help),
          ),
          _buildTile(
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () => Get.toNamed(AppRoutes.privacyPolicy),
          ),
          _buildTile(
            icon: Icons.article_outlined,
            title: 'Terms of Service',
            onTap: () => Get.toNamed(AppRoutes.termsOfService),
          ),
          const SizedBox(height: 16),
          _buildSectionHeader('Danger Zone'),
          _buildTile(
            icon: Icons.logout,
            title: 'Log Out',
            iconColor: AppColors.error,
            titleColor: AppColors.error,
            onTap: () => _confirmLogout(context),
          ),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'HeartCare v1.0.0',
              style: AppFonts.bodySmall.copyWith(color: AppColors.textLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
      child: Text(
        title,
        style: AppFonts.labelSmall.copyWith(
          color: AppColors.textLight,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
    Color iconColor = AppColors.primary,
    Color titleColor = AppColors.textPrimary,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(
          title,
          style: AppFonts.bodyMedium.copyWith(
            color: titleColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: trailing ??
            const Icon(Icons.chevron_right, color: AppColors.textLight),
        onTap: onTap,
      ),
    );
  }

  static const _languages = [
    {'name': 'English', 'flag': '🇺🇸', 'code': 'en', 'country': 'US'},
    {'name': 'اردو (Urdu)', 'flag': '🇵🇰', 'code': 'ur', 'country': 'PK'},
    {'name': 'العربية (Arabic)', 'flag': '🇸🇦', 'code': 'ar', 'country': 'SA'},
    {'name': 'हिंदी (Hindi)', 'flag': '🇮🇳', 'code': 'hi', 'country': 'IN'},
  ];

  Widget _buildLanguagePicker() {
    final current = Get.locale?.languageCode ?? 'en';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          children: _languages.map((lang) {
            final selected = lang['code'] == current;
            return ListTile(
              leading: Text(lang['flag']!, style: const TextStyle(fontSize: 24)),
              title: Text(
                lang['name']!,
                style: AppFonts.bodyMedium.copyWith(
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
              trailing: selected
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : null,
              onTap: () async {
                final locale = Locale(lang['code']!, lang['country']!);
                Get.updateLocale(locale);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('lang_code', lang['code']!);
                await prefs.setString('lang_country', lang['country']!);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final isLoading = false.obs;

    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentCtrl,
              decoration: const InputDecoration(labelText: 'Current Password'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: newCtrl,
              decoration: const InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmCtrl,
              decoration: const InputDecoration(labelText: 'Confirm New Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          Obx(() => ElevatedButton(
            onPressed: isLoading.value
                ? null
                : () async {
                    if (newCtrl.text != confirmCtrl.text) {
                      Get.snackbar('Error', 'Passwords do not match');
                      return;
                    }
                    isLoading.value = true;
                    try {
                      final authService = Get.find<AuthService>();
                      await authService.changePassword(
                        currentPassword: currentCtrl.text,
                        newPassword: newCtrl.text,
                      );
                      Get.back();
                      Get.snackbar('Success', 'Password changed successfully');
                    } catch (e) {
                      Get.snackbar('Error', e.toString());
                    } finally {
                      isLoading.value = false;
                    }
                  },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: isLoading.value
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Text('Update', style: TextStyle(color: Colors.white)),
          )),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              final authService = Get.find<AuthService>();
              authService.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}