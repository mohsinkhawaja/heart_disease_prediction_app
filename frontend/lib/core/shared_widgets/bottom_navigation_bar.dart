import 'package:flutter/material.dart';
import 'package:frontend/core/constants/app_colors.dart';
import 'package:frontend/core/constants/app_fonts.dart';
import 'package:frontend/core/services/auth_service.dart';
import 'package:frontend/routes/app_routes.dart';
import 'package:get/get.dart';

class CustomBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final List<CustomBottomNavItem> items;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final double? elevation;

  const CustomBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: backgroundColor ?? AppColors.surface,
      selectedItemColor: selectedItemColor ?? AppColors.primary,
      unselectedItemColor: unselectedItemColor ?? AppColors.grey,
      elevation: elevation ?? 8.0,
      selectedLabelStyle: AppFonts.labelSmall.copyWith(
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: AppFonts.labelSmall,
      items: items.map((item) => BottomNavigationBarItem(
        icon: Icon(item.icon, size: 24),
        activeIcon: Icon(item.activeIcon ?? item.icon, size: 24),
        label: item.label,
        tooltip: item.tooltip,
        backgroundColor: item.backgroundColor,
      )).toList(),
    );
  }

  // Factory constructor for patient navigation
  factory CustomBottomNavigationBar.patient({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return CustomBottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: AppColors.patient,
      items: [
        CustomBottomNavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Home',
          tooltip: 'Dashboard',
        ),
        CustomBottomNavItem(
          icon: Icons.favorite_outline,
          activeIcon: Icons.favorite,
          label: 'ECG Analysis',
          tooltip: 'Upload and analyze ECG',
        ),
        CustomBottomNavItem(
          icon: Icons.history_outlined,
          activeIcon: Icons.history,
          label: 'History',
          tooltip: 'View consultation history',
        ),
        CustomBottomNavItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profile',
          tooltip: 'Manage profile',
        ),
      ],
    );
  }

  // Factory constructor for doctor navigation
  factory CustomBottomNavigationBar.doctor({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return CustomBottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: AppColors.doctor,
      items: [
        CustomBottomNavItem(
          icon: Icons.dashboard_outlined,
          activeIcon: Icons.dashboard,
          label: 'Dashboard',
          tooltip: 'Doctor dashboard',
        ),
        CustomBottomNavItem(
          icon: Icons.people_outline,
          activeIcon: Icons.people,
          label: 'Patients',
          tooltip: 'View assigned patients',
        ),
        CustomBottomNavItem(
          icon: Icons.assignment_outlined,
          activeIcon: Icons.assignment,
          label: 'Reviews',
          tooltip: 'ECG reviews',
        ),
        CustomBottomNavItem(
          icon: Icons.medical_services_outlined,
          activeIcon: Icons.medical_services,
          label: 'Prescriptions',
          tooltip: 'Manage prescriptions',
        ),
        CustomBottomNavItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person,
          label: 'Profile',
          tooltip: 'Manage profile',
        ),
      ],
    );
  }

  // Factory constructor for admin navigation
  factory CustomBottomNavigationBar.admin({
    required int currentIndex,
    required Function(int) onTap,
  }) {
    return CustomBottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      selectedItemColor: AppColors.admin,
      items: [
        CustomBottomNavItem(
          icon: Icons.admin_panel_settings_outlined,
          activeIcon: Icons.admin_panel_settings,
          label: 'Dashboard',
          tooltip: 'Admin dashboard',
        ),
        CustomBottomNavItem(
          icon: Icons.people_outline,
          activeIcon: Icons.people,
          label: 'Users',
          tooltip: 'Manage users',
        ),
        CustomBottomNavItem(
          icon: Icons.medical_information_outlined,
          activeIcon: Icons.medical_information,
          label: 'Doctors',
          tooltip: 'Doctor approvals',
        ),
        CustomBottomNavItem(
          icon: Icons.report_outlined,
          activeIcon: Icons.report,
          label: 'Reports',
          tooltip: 'System reports',
        ),
        CustomBottomNavItem(
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings,
          label: 'Settings',
          tooltip: 'System settings',
        ),
      ],
    );
  }
}

class CustomBottomNavItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final String? tooltip;
  final Color? backgroundColor;

  CustomBottomNavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.tooltip,
    this.backgroundColor,
  });
}

// Role-based bottom navigation controller
class RoleBasedBottomNavController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();
  
  final RxInt _currentIndex = 0.obs;
  
  int get currentIndex => _currentIndex.value;
  
  void changeIndex(int index) {
    _currentIndex.value = index;
    _navigateToPage(index);
  }
  
  void _navigateToPage(int index) {
    final user = _authService.currentUser;
    if (user == null) return;
    
    switch (user.userType) {
      case 'patient':
        _navigatePatientPage(index);
        break;
      case 'doctor':
        _navigateDoctorPage(index);
        break;
      case 'admin':
        _navigateAdminPage(index);
        break;
    }
  }
  
  void _navigatePatientPage(int index) {
    switch (index) {
      case 0:
        Get.offAllNamed(AppRoutes.patientDashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.ecgUpload);
        break;
      case 2:
        Get.toNamed(AppRoutes.consultationHistory);
        break;
      case 3:
        Get.toNamed(AppRoutes.patientProfile);
        break;
    }
  }

  void _navigateDoctorPage(int index) {
    switch (index) {
      case 0:
        Get.offAllNamed(AppRoutes.doctorDashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.patientList);
        break;
      case 2:
        Get.toNamed(AppRoutes.pendingReviews);
        break;
      case 3:
        Get.toNamed(AppRoutes.doctorPrescriptions);
        break;
      case 4:
        Get.toNamed(AppRoutes.doctorProfile);
        break;
    }
  }

  void _navigateAdminPage(int index) {
    switch (index) {
      case 0:
        Get.offAllNamed(AppRoutes.adminDashboard);
        break;
      case 1:
        Get.toNamed(AppRoutes.userManagement);
        break;
      case 2:
        Get.toNamed(AppRoutes.doctorApproval);
        break;
      case 3:
        Get.toNamed(AppRoutes.systemReports);
        break;
      case 4:
        Get.toNamed(AppRoutes.settings);
        break;
    }
  }
  
  Widget getBottomNavigationBar() {
    final user = _authService.currentUser;
    if (user == null) return const SizedBox.shrink();
    
    return Obx(() {
      switch (user.userType) {
        case 'patient':
          return CustomBottomNavigationBar.patient(
            currentIndex: _currentIndex.value,
            onTap: changeIndex,
          );
        case 'doctor':
          return CustomBottomNavigationBar.doctor(
            currentIndex: _currentIndex.value,
            onTap: changeIndex,
          );
        case 'admin':
          return CustomBottomNavigationBar.admin(
            currentIndex: _currentIndex.value,
            onTap: changeIndex,
          );
        default:
          return const SizedBox.shrink();
      }
    });
  }
}

// Custom floating action button for navigation
class CustomFloatingActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final String? heroTag;

  const CustomFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? Colors.white,
      tooltip: tooltip,
      heroTag: heroTag,
      child: Icon(icon),
    );
  }

  // Factory for ECG upload FAB
  factory CustomFloatingActionButton.ecgUpload({
    required VoidCallback onPressed,
  }) {
    return CustomFloatingActionButton(
      onPressed: onPressed,
      icon: Icons.add_a_photo,
      tooltip: 'Upload ECG',
      backgroundColor: AppColors.heartRate,
      heroTag: 'ecg_upload',
    );
  }

  // Factory for emergency FAB
  factory CustomFloatingActionButton.emergency({
    required VoidCallback onPressed,
  }) {
    return CustomFloatingActionButton(
      onPressed: onPressed,
      icon: Icons.emergency,
      tooltip: 'Emergency',
      backgroundColor: AppColors.error,
      heroTag: 'emergency',
    );
  }
}
