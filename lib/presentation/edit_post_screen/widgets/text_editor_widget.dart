import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class TextEditorWidget extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final int characterCount;
  final bool isWarning;
  final VoidCallback onEmojiTap;
  final bool isEnabled;

  const TextEditorWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.characterCount,
    required this.isWarning,
    required this.onEmojiTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Post Content', style: theme.textTheme.titleMedium),
            Row(
              children: [
                Text(
                  '$characterCount',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isWarning
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isWarning ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                Text(
                  ' / 5000',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),

        SizedBox(height: 1.h),

        // Text Editor
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isWarning
                  ? theme.colorScheme.error
                  : theme.colorScheme.outline,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              TextField(
                controller: controller,
                focusNode: focusNode,
                enabled: isEnabled,
                maxLines: 8,
                maxLength: 5000,
                style: theme.textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Write your Facebook post here...',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.6,
                    ),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(4.w),
                  counterText: '',
                ),
              ),

              // Emoji Button
              Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outline, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    InkWell(
                      onTap: isEnabled ? onEmojiTap : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: EdgeInsets.all(1.w),
                        child: Row(
                          children: [
                            CustomIconWidget(
                              iconName: 'emoji_emotions',
                              color: isEnabled
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.5),
                              size: 20,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              'Add Emoji',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: isEnabled
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Warning Message
        if (isWarning) ...[
          SizedBox(height: 1.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'warning',
                color: theme.colorScheme.error,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'Approaching character limit. Facebook posts work best under 5000 characters.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
