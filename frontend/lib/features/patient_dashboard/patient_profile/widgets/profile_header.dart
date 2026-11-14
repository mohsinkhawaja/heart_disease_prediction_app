import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/models/user.dart';
import '../../../../core/services/api_service.dart';

class ProfileHeader extends StatelessWidget {
  final User? user;
  final VoidCallback? onAvatarTap;

  const ProfileHeader({super.key, this.user, this.onAvatarTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.patient, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // Avatar
          GestureDetector(
            onTap: onAvatarTap,
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 3,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 47,
                    backgroundColor: Colors.transparent,
                    backgroundImage:
                        user?.profilePictureUrl != null
                            ? NetworkImage(
                              '${ApiService.baseUrl}${user!.profilePictureUrl}',
                            )
                            : null,
                    child:
                        user?.profilePictureUrl == null
                            ? Text(
                              user?.initials ?? 'P',
                              style: AppFonts.headlineLarge.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                            : null,
                  ),
                ),
                if (onAvatarTap != null)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.patient, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: AppColors.patient,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Name
          Text(
            user?.fullName ?? 'Patient',
            style: AppFonts.headlineMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 4),

          // Email
          Text(
            user?.email ?? '',
            style: AppFonts.bodyLarge.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // User type badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
            ),
            child: Text(
              user?.roleDisplay ?? 'Patient',
              style: AppFonts.bodySmall.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          if (user != null) ...[
            const SizedBox(height: 16),

            // Additional info
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildInfoItem(
                  icon: Icons.cake_outlined,
                  label: 'Age',
                  value: user!.age?.toString() ?? 'N/A',
                ),
                _buildInfoItem(
                  icon: Icons.bloodtype_outlined,
                  label: 'Blood Type',
                  value: user!.bloodType ?? 'N/A',
                ),
                _buildInfoItem(
                  icon: Icons.person_outline,
                  label: 'Gender',
                  value: user!.gender?.capitalize ?? 'N/A',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withValues(alpha: 0.8), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppFonts.bodyMedium.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: AppFonts.bodySmall.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

extension StringCapitalization on String {
  String? get capitalize {
    if (isEmpty) return null;
    return this[0].toUpperCase() + substring(1);
  }
}
