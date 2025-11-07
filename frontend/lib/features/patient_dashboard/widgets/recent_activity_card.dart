import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';
import '../../../../core/models/ecg_record.dart';

class RecentActivityCard extends StatelessWidget {
  final ECGRecord ecgRecord;
  final VoidCallback? onTap;

  const RecentActivityCard({
    super.key,
    required this.ecgRecord,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Status Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getStatusColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  _getStatusIcon(),
                  color: _getStatusColor(),
                  size: 24,
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ecgRecord.originalFilename,
                            style: AppFonts.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildStatusChip(),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getTimeAgo(),
                      style: AppFonts.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (ecgRecord.aiPrediction != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Analysis: ${ecgRecord.aiPrediction}',
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              
              // Arrow
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.textLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    final color = _getStatusColor();
    final text = _getStatusText();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Text(
        text,
        style: AppFonts.bodySmall.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getStatusColor() {
    if (ecgRecord.requiresImmediateAttention) {
      return AppColors.error;
    }
    
    switch (ecgRecord.priorityLevel) {
      case 'urgent':
        return AppColors.error;
      case 'high':
        return AppColors.warning;
      case 'normal':
        return AppColors.info;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.info;
    }
  }

  IconData _getStatusIcon() {
    if (ecgRecord.isReviewed) {
      return Icons.check_circle_outline;
    } else if (ecgRecord.aiPrediction != null) {
      return Icons.analytics_outlined;
    } else {
      return Icons.schedule;
    }
  }

  String _getStatusText() {
    if (ecgRecord.requiresImmediateAttention) {
      return 'Urgent';
    }
    
    if (ecgRecord.isReviewed) {
      return 'Reviewed';
    } else if (ecgRecord.aiPrediction != null) {
      return 'Analyzed';
    } else {
      return 'Pending';
    }
  }

  String _getTimeAgo() {
    final now = DateTime.now();
    final difference = now.difference(ecgRecord.createdAt);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${(difference.inDays / 7).floor()}w ago';
    }
  }
}
