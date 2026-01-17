import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class SwipeHintWidget extends StatelessWidget {
  const SwipeHintWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildHintItem(
            theme: theme,
            icon: 'arrow_back',
            label: 'Swipe left to skip',
            color: theme.colorScheme.error,
          ),
          Container(
            width: 1,
            height: 4.h,
            color: theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
          _buildHintItem(
            theme: theme,
            icon: 'arrow_forward',
            label: 'Swipe right to post',
            color: theme.colorScheme.tertiary,
          ),
        ],
      ),
    );
  }

  Widget _buildHintItem({
    required ThemeData theme,
    required String icon,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: CustomIconWidget(iconName: icon, color: color, size: 20),
        ),
        SizedBox(width: 2.w),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
