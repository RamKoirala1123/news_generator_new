import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NewsCardWidget extends StatelessWidget {
  final Map<String, dynamic> newsItem;
  final double horizontalOffset;

  const NewsCardWidget({
    super.key,
    required this.newsItem,
    required this.horizontalOffset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSwipingLeft = horizontalOffset < -0.1;
    final isSwipingRight = horizontalOffset > 0.1;
    final swipeProgress = horizontalOffset.abs().clamp(0.0, 1.0);

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSection(theme),
                Expanded(child: _buildContentSection(theme)),
              ],
            ),
          ),
        ),
        if (isSwipingLeft || isSwipingRight)
          _buildSwipeOverlay(theme, isSwipingLeft, swipeProgress),
      ],
    );
  }

  Widget _buildImageSection(ThemeData theme) {
    return SizedBox(
      height: 45.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomImageWidget(
            imageUrl: newsItem["imageUrl"] as String,
            width: double.infinity,
            height: 45.h,
            fit: BoxFit.cover,
            semanticLabel: newsItem["semanticLabel"] as String,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.7),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection(ThemeData theme) {
    final publishedDate = newsItem["publishedDate"] as DateTime;
    final timeAgo = _getTimeAgo(publishedDate);

    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            newsItem["title"] as String,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.h),
          Expanded(
            child: Text(
              newsItem["preview"] as String,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              CustomIconWidget(
                iconName: 'article',
                color: theme.colorScheme.primary,
                size: 16,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  newsItem["source"] as String,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 2.w),
              CustomIconWidget(
                iconName: 'schedule',
                color: theme.colorScheme.onSurfaceVariant,
                size: 14,
              ),
              SizedBox(width: 1.w),
              Text(
                timeAgo,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSwipeOverlay(ThemeData theme, bool isLeft, double progress) {
    final color = isLeft
        ? theme.colorScheme.error.withValues(alpha: 0.9 * progress)
        : theme.colorScheme.tertiary.withValues(alpha: 0.9 * progress);
    final icon = isLeft ? 'close' : 'send';
    final label = isLeft ? 'SKIP' : 'POST';

    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(iconName: icon, color: Colors.white, size: 64),
            SizedBox(height: 2.h),
            Text(
              label,
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
