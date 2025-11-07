import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/doctor_document.dart';

class DocumentCard extends StatelessWidget {
  final DoctorDocument document;
  final VoidCallback onDelete;
  final VoidCallback onDownload;

  const DocumentCard({
    super.key,
    required this.document,
    required this.onDelete,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildDocumentIcon(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.documentType,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        document.fileNameDisplay,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _buildStatusChip(),
              ],
            ),
            const SizedBox(height: 12),
            _buildDocumentInfo(),
            if (document.verificationNotes != null) ...[
              const SizedBox(height: 12),
              _buildVerificationNotes(),
            ],
            const SizedBox(height: 16),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentIcon() {
    IconData icon;
    Color color;

    if (document.mimeType.contains('pdf')) {
      icon = Icons.picture_as_pdf;
      color = AppColors.error;
    } else if (document.mimeType.contains('image')) {
      icon = Icons.image;
      color = AppColors.primary;
    } else if (document.mimeType.contains('doc')) {
      icon = Icons.description;
      color = AppColors.info;
    } else {
      icon = Icons.insert_drive_file;
      color = AppColors.textSecondary;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildStatusChip() {
    Color backgroundColor;
    Color textColor;
    IconData? icon;

    switch (document.verificationStatus) {
      case 'approved':
        backgroundColor = AppColors.success;
        textColor = Colors.white;
        icon = Icons.check_circle;
        break;
      case 'rejected':
        backgroundColor = AppColors.error;
        textColor = Colors.white;
        icon = Icons.cancel;
        break;
      case 'under_review':
        backgroundColor = AppColors.warning;
        textColor = Colors.white;
        icon = Icons.schedule;
        break;
      case 'pending':
      default:
        backgroundColor = AppColors.textLight;
        textColor = Colors.white;
        icon = Icons.pending;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: textColor),
          const SizedBox(width: 4),
          Text(
            document.statusDisplayText,
            style: TextStyle(
              color: textColor,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentInfo() {
    return Row(
      children: [
        _buildInfoItem('Size', document.fileSizeDisplay),
        const SizedBox(width: 16),
        _buildInfoItem('Type', document.documentType),
        const SizedBox(width: 16),
        if (document.isPrimary)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'PRIMARY',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: AppColors.textLight,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildVerificationNotes() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            document.isRejected
                ? AppColors.error.withValues(alpha: 0.1)
                : AppColors.info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color:
              document.isRejected
                  ? AppColors.error.withValues(alpha: 0.3)
                  : AppColors.info.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            document.isRejected ? 'Rejection Notes' : 'Verification Notes',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: document.isRejected ? AppColors.error : AppColors.info,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            document.verificationNotes!,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDownload,
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Download'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              side: BorderSide(color: AppColors.primary),
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 16),
            label: const Text('Delete'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 8),
              side: BorderSide(color: AppColors.error),
              foregroundColor: AppColors.error,
            ),
          ),
        ),
      ],
    );
  }
}
