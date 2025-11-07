import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/constants/app_strings.dart';
import 'package:frontend/core/shared_widgets/custom_appbar.dart';
import 'package:frontend/core/shared_widgets/loading_overlay.dart';
import 'package:frontend/features/patient_dashboard/dashboard/presentation/viewmodel/patient_home_viewmodel.dart';
import 'package:get/get.dart';
import 'package:frontend/core/shared_widgets/bottom_navigation_bar.dart';

class PatientHomeView extends GetView<PatientHomeViewModel> {
  const PatientHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar.patient(
        // The app bar now fetches the user's name and has a menu icon
        title:
            'Welcome, ${controller.currentUser.value?.fullName ?? 'Patient'}',
        leading: Builder(
          builder:
              (context) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: controller.showNotifications,
          ),
        ],
        backgroundColor: AppColors.background,
      ),
      drawer: _buildDrawer(context),
      body: Obx(
        () => LoadingOverlay(
          isLoading: controller.isLoading.value,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Welcome and educational content
                _buildWelcomeSection(),

                const SizedBox(height: 32),

                // Patient report customization form
                _buildReportInfoForm(context),

                const SizedBox(height: 32),

                // AI-powered feature showcase
                _buildFeatureShowcase(),

                const SizedBox(height: 32),

                // Action buttons for camera and gallery
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: controller.openCamera,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Take a photo'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.patient,
                          foregroundColor: AppColors.buttonText,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: controller.openGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Upload from gallery'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: AppColors.surfaceVariant,
                          foregroundColor: AppColors.textPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.openCamera,
        backgroundColor: AppColors.patient,
        shape: const CircleBorder(),
        child: const Icon(Icons.camera_alt_outlined, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: CustomBottomNavigationBar.patient(
        currentIndex: controller.currentTabIndex.value,
        onTap: controller.onTabChanged,
      ),
    );
  }

  Widget _buildReportInfoForm(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: controller.reportFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Customize Report Patient Info',
              style: AppFonts.titleLarge.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.reportNameController,
              decoration: const InputDecoration(
                labelText: 'Patient Name (override)',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.reportAgeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Age (override)',
                prefixIcon: Icon(Icons.cake_outlined),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue:
                  controller.reportGender.value.isEmpty
                      ? null
                      : controller.reportGender.value,
              decoration: const InputDecoration(
                labelText: 'Gender (override)',
                prefixIcon: Icon(Icons.wc_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'male', child: Text('Male')),
                DropdownMenuItem(value: 'female', child: Text('Female')),
                DropdownMenuItem(value: 'other', child: Text('Other')),
              ],
              onChanged: (v) => controller.reportGender.value = v ?? '',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.reportDateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Report Date',
                prefixIcon: const Icon(Icons.date_range_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.edit_calendar_outlined),
                  onPressed: () => controller.pickReportDate(context),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: controller.reportAdditionalInfoController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Additional Info (printed on report)',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.note_alt_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: controller.saveReportOverrides,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Report Info'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.patient),
            child: Text(
              controller.currentUser.value?.fullName ?? 'Patient',
              style: AppFonts.headlineSmall.copyWith(
                color: AppColors.buttonText,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text(AppStrings.dashboard),
            onTap: controller.navigateToDashboard,
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text(AppStrings.logout),
            onTap: controller.showLogoutDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Your Heart Health Partner',
          style: AppFonts.headlineLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'Get AI-powered insights and professional reviews for your ECG images. It’s simple, fast, and secure.',
          style: AppFonts.bodyLarge.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildFeatureShowcase() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.patient.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.patient.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Discover what’s new!',
            style: AppFonts.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.patient,
            ),
          ),
          const SizedBox(height: 8),
          _buildFeatureItem(
            icon: Icons.flash_on_outlined,
            title: 'Instant AI Analysis',
            subtitle:
                'Upload any ECG image and get a quick prediction in seconds.',
          ),
          _buildFeatureItem(
            icon: Icons.person_add_alt_outlined,
            title: 'Expert Validation',
            subtitle:
                'Get your AI results reviewed and validated by certified doctors.',
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.patient, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppFonts.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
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
