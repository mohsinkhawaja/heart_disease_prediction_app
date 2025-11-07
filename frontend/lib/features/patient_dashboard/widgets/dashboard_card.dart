import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool isLoading;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    icon,
                    color: color,
                    size: 24,
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.arrow_forward_ios,
                      color: color.withValues(alpha: 0.6),
                      size: 16,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (isLoading)
                const SizedBox(
                  width: 40,
                  height: 20,
                  child: LinearProgressIndicator(),
                )
              else
                Text(
                  value,
                  style: AppFonts.headlineMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppFonts.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: AppFonts.bodySmall.copyWith(
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Factory constructors for different card types
  factory DashboardCard.ecgRecords({
    required String totalCount,
    required String pendingCount,
    VoidCallback? onTap,
  }) {
    return DashboardCard(
      title: 'ECG Records',
      value: totalCount,
      subtitle: '$pendingCount pending review',
      icon: Icons.favorite_outline,
      color: AppColors.heartRate,
      onTap: onTap,
    );
  }

  factory DashboardCard.consultations({
    required String count,
    VoidCallback? onTap,
  }) {
    return DashboardCard(
      title: 'Consultations',
      value: count,
      subtitle: 'Doctors consulted',
      icon: Icons.medical_services_outlined,
      color: AppColors.doctor,
      onTap: onTap,
    );
  }

  factory DashboardCard.prescriptions({
    required String count,
    VoidCallback? onTap,
  }) {
    return DashboardCard(
      title: 'Prescriptions',
      value: count,
      subtitle: 'Active prescriptions',
      icon: Icons.medication_outlined,
      color: AppColors.secondary,
      onTap: onTap,
    );
  }

  factory DashboardCard.loading({
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return DashboardCard(
      title: title,
      value: '',
      icon: icon,
      color: color,
      isLoading: true,
    );
  }
}
