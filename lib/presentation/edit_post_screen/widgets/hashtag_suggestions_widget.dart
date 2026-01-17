import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class HashtagSuggestionsWidget extends StatelessWidget {
  final List<String> hashtags;
  final Function(String) onHashtagTap;
  final bool isEnabled;

  const HashtagSuggestionsWidget({
    super.key,
    required this.hashtags,
    required this.onHashtagTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Suggested Hashtags', style: theme.textTheme.titleMedium),
        SizedBox(height: 1.h),
        SizedBox(
          height: 5.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hashtags.length,
            separatorBuilder: (context, index) => SizedBox(width: 2.w),
            itemBuilder: (context, index) {
              final hashtag = hashtags[index];
              return InkWell(
                onTap: isEnabled ? () => onHashtagTap(hashtag) : null,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: isEnabled
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isEnabled
                          ? theme.colorScheme.primary.withValues(alpha: 0.3)
                          : theme.colorScheme.outline.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      hashtag,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: isEnabled
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.5,
                              ),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
