import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ImageSectionWidget extends StatelessWidget {
  final String? imagePath;
  final String semanticLabel;
  final VoidCallback onReplaceImage;

  const ImageSectionWidget({
    super.key,
    required this.imagePath,
    required this.semanticLabel,
    required this.onReplaceImage,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 25.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.colorScheme.surfaceContainerHighest,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image Display
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: imagePath != null
                ? (imagePath!.startsWith('http')
                      ? CustomImageWidget(
                          imageUrl: imagePath!,
                          width: double.infinity,
                          height: 25.h,
                          fit: BoxFit.cover,
                          semanticLabel: semanticLabel,
                        )
                      : Image.file(
                          File(imagePath!),
                          width: double.infinity,
                          height: 25.h,
                          fit: BoxFit.cover,
                          semanticLabel: semanticLabel,
                        ))
                : Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomIconWidget(
                          iconName: 'image',
                          color: theme.colorScheme.onSurfaceVariant,
                          size: 48,
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'No image selected',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          // Replace Image Button Overlay
          Positioned(
            bottom: 2.h,
            right: 4.w,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onReplaceImage,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: theme.colorScheme.outline,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomIconWidget(
                        iconName: 'photo_camera',
                        color: theme.colorScheme.primary,
                        size: 18,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Replace Image',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
