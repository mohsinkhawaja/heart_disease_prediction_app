import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';

class QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool enabled;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha:enabled ? 0.1 : 0.05),
                color.withValues(alpha:enabled ? 0.05 : 0.02),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                color: enabled ? color : color.withValues(alpha: 0.5),
                size: 24,
              ),
              const Spacer(),
              Text(
                title,
                style: AppFonts.bodyMedium.copyWith(
                  color: enabled ? AppColors.textPrimary : AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppFonts.bodySmall.copyWith(
                  color: enabled ? AppColors.textSecondary : AppColors.textLight,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Factory constructors for common actions
  factory QuickActionCard.uploadECG({
    VoidCallback? onTap,
  }) {
    return QuickActionCard(
      title: 'Upload ECG',
      subtitle: 'Get AI analysis',
      icon: Icons.add_a_photo,
      color: AppColors.heartRate,
      onTap: onTap,
    );
  }

  factory QuickActionCard.findDoctors({
    VoidCallback? onTap,
  }) {
    return QuickActionCard(
      title: 'Find Doctors',
      subtitle: 'Consult specialists',
      icon: Icons.search,
      color: AppColors.doctor,
      onTap: onTap,
    );
  }

  factory QuickActionCard.viewReports({
    VoidCallback? onTap,
  }) {
    return QuickActionCard(
      title: 'View Reports',
      subtitle: 'Download reports',
      icon: Icons.description,
      color: AppColors.info,
      onTap: onTap,
    );
  }

  factory QuickActionCard.emergency({
    VoidCallback? onTap,
  }) {
    return QuickActionCard(
      title: 'Emergency',
      subtitle: 'Get help now',
      icon: Icons.emergency,
      color: AppColors.error,
      onTap: onTap,
    );
  }

  factory QuickActionCard.disabled({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return QuickActionCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      color: color,
      enabled: false,
    );
  }
}
