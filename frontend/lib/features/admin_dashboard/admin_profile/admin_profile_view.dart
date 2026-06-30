import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_fonts.dart';
import '../../../core/models/user.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/shared_widgets/custom_appbar.dart';

class AdminProfileView extends StatelessWidget {
  const AdminProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final userObs = Rx<User?>(authService.currentUser);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar.admin(
        title: 'Admin Profile',
      ),
      body: Obx(() {
        final user = userObs.value;
        if (user == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _changeProfilePicture(authService, userObs),
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: AppColors.admin.withValues(alpha: 0.15),
                      backgroundImage: user.profilePictureUrl != null
                          ? NetworkImage(
                              '${ApiService.baseUrl}${user.profilePictureUrl}',
                            )
                          : null,
                      child: user.profilePictureUrl == null
                          ? Text(
                              user.initials,
                              style: AppFonts.headlineLarge.copyWith(
                                color: AppColors.admin,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.admin, width: 2),
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: AppColors.admin,
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user.fullName,
                style: AppFonts.headlineSmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'System Administrator',
                style: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.admin.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'ADMIN',
                  style: AppFonts.labelSmall.copyWith(
                    color: AppColors.admin,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              _buildInfoCard([
                _buildInfoRow(Icons.email_outlined, 'Email', user.email),
                _buildInfoRow(Icons.phone_outlined, 'Phone', user.phone ?? 'Not set'),
                _buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Member Since',
                  '${user.createdAt.year}-${user.createdAt.month.toString().padLeft(2, '0')}-${user.createdAt.day.toString().padLeft(2, '0')}',
                ),
                _buildInfoRow(
                  Icons.verified_outlined,
                  'Account Status',
                  user.isActive ? 'Active' : 'Inactive',
                  valueColor: user.isActive ? AppColors.success : AppColors.error,
                ),
                _buildInfoRow(
                  Icons.login_outlined,
                  'Last Login',
                  user.lastLoginDisplay,
                ),
              ]),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showEditNameDialog(
                    context,
                    authService,
                    user.fullName,
                    userObs,
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.admin),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, color: AppColors.admin),
                  label: Text(
                    'Edit Profile',
                    style: AppFonts.labelLarge.copyWith(
                      color: AppColors.admin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showChangePasswordDialog(authService),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: const BorderSide(color: AppColors.admin),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.lock_outline, color: AppColors.admin),
                  label: Text(
                    'Change Password',
                    style: AppFonts.labelLarge.copyWith(
                      color: AppColors.admin,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _changeProfilePicture(
    AuthService authService,
    Rx<User?> userObs,
  ) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;
    final success = await authService.uploadProfilePicture(image);
    if (success) {
      userObs.value = authService.currentUser;
    }
  }

  void _showChangePasswordDialog(AuthService authService) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newController,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (newController.text != confirmController.text) {
                Get.snackbar('Error', 'Passwords do not match');
                return;
              }
              if (!authService.isPasswordStrong(newController.text)) {
                Get.snackbar('Error', 'New password is not strong enough');
                return;
              }
              try {
                final success = await authService.changePassword(
                  currentPassword: currentController.text,
                  newPassword: newController.text,
                );
                if (success) {
                  Get.back();
                }
              } on ApiException catch (e) {
                Get.snackbar('Error', e.message);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.admin),
            child: const Text('Change', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.admin, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.bodySmall.copyWith(color: AppColors.textLight),
                ),
                Text(
                  value,
                  style: AppFonts.bodyMedium.copyWith(
                    color: valueColor ?? AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditNameDialog(
    BuildContext context,
    AuthService authService,
    String current,
    Rx<User?> userObs,
  ) {
    final ctrl = TextEditingController(text: current);
    Get.dialog(
      AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Full Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                final success =
                    await authService.updateProfile({'full_name': ctrl.text.trim()});
                if (success) {
                  userObs.value = authService.currentUser;
                  Get.back();
                  Get.snackbar('Success', 'Profile updated');
                }
              } catch (e) {
                Get.snackbar('Error', e.toString());
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.admin),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}