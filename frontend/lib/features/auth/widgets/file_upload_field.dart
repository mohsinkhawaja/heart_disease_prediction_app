import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_fonts.dart';

class FileUploadField extends StatelessWidget {
  final String label;
  final String? hint;
  final Function(XFile?) onFileSelected;
  final Rx<XFile?> selectedFile;
  final List<String> acceptedTypes;
  final int maxSizeInMB;
  final bool required;

  const FileUploadField({
    super.key,
    required this.label,
    this.hint,
    required this.onFileSelected,
    required this.selectedFile,
    this.acceptedTypes = const ['.pdf', '.jpg', '.jpeg', '.png'],
    this.maxSizeInMB = 10,
    this.required = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label
        Row(
          children: [
            Text(
              label,
              style: AppFonts.labelMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (required) ...[
              const SizedBox(width: 4),
              const Text('*', style: TextStyle(color: AppColors.error)),
            ],
          ],
        ),
        const SizedBox(height: 8),

        // Upload Area
        Obx(
          () => GestureDetector(
            onTap: _selectFile,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(
                  color:
                      selectedFile.value != null
                          ? AppColors.success
                          : AppColors.border,
                  style: BorderStyle.solid,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
                color:
                    selectedFile.value != null
                        ? AppColors.success.withValues(alpha: 0.05)
                        : AppColors.background,
              ),
              child:
                  selectedFile.value != null
                      ? _buildSelectedFileWidget()
                      : _buildUploadPromptWidget(),
            ),
          ),
        ),

        // Helper Text
        const SizedBox(height: 8),
        Text(
          hint ??
              'Accepted formats: ${acceptedTypes.join(', ')} (Max: ${maxSizeInMB}MB)',
          style: AppFonts.bodySmall.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildUploadPromptWidget() {
    return Column(
      children: [
        const Icon(
          Icons.cloud_upload_outlined,
          size: 48,
          color: AppColors.textSecondary,
        ),
        const SizedBox(height: 12),
        Text(
          'Tap to select file',
          style: AppFonts.bodyLarge.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose from device storage',
          style: AppFonts.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildSelectedFileWidget() {
    final file = selectedFile.value!;
    final fileName = file.name;

    return FutureBuilder<int>(
      future: file.length(),
      builder: (context, snapshot) {
        final fileSize =
            snapshot.hasData
                ? _formatFileSize(snapshot.data!)
                : 'Loading size...';

        return Row(
          children: [
            // File Icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                _getFileIcon(fileName),
                color: AppColors.success,
                size: 24,
              ),
            ),

            const SizedBox(width: 12),

            // File Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: AppFonts.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fileSize,
                    style: AppFonts.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Remove Button
            IconButton(
              onPressed: () => onFileSelected(null),
              icon: const Icon(Icons.close, color: AppColors.error, size: 20),
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              padding: EdgeInsets.zero,
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions:
            acceptedTypes.map((e) => e.replaceAll('.', '')).toList(),
        allowMultiple: false,
        withData: kIsWeb, // Required for web
      );

      if (result != null && result.files.isNotEmpty) {
        final platformFile = result.files.first;
        XFile file;

        if (kIsWeb) {
          if (platformFile.bytes != null) {
            file = XFile.fromData(
              platformFile.bytes!,
              name: platformFile.name,
              length: platformFile.size,
            );
          } else {
            return;
          }
        } else {
          file = XFile(platformFile.path!);
        }

        // Validate file size
        final fileSize = platformFile.size;
        final maxSizeInBytes = maxSizeInMB * 1024 * 1024;

        if (fileSize > maxSizeInBytes) {
          // Show error
          return;
        }

        onFileSelected(file);
      }
    } catch (e) {
      // Handle error
    }
  }

  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return Icons.image;
      case 'doc':
      case 'docx':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}
