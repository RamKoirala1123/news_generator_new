import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom bottom navigation bar widget for the news aggregation app.
/// Implements thumb-reachable navigation with haptic feedback.
///
/// This widget is parameterized and reusable - navigation logic should be
/// handled by the parent widget, not hardcoded here.
class CustomBottomBar extends StatelessWidget {
  /// Current selected index
  final int currentIndex;

  /// Callback when a navigation item is tapped
  final Function(int) onTap;

  /// Optional badge count for the home tab (unread news count)
  final int? homeBadgeCount;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.homeBadgeCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            // Provide haptic feedback for navigation
            HapticFeedback.lightImpact();
            onTap(index);
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onSurfaceVariant,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: [
            // Home Tab - Main swipeable news feed
            BottomNavigationBarItem(
              icon: _buildIconWithBadge(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                isActive: currentIndex == 0,
                badgeCount: homeBadgeCount,
                colorScheme: colorScheme,
              ),
              label: 'Home',
              tooltip: 'Swipeable news feed',
            ),

            // Settings Tab - RSS source management and preferences
            BottomNavigationBarItem(
              icon: Icon(
                currentIndex == 1 ? Icons.settings : Icons.settings_outlined,
                size: 24,
              ),
              label: 'Settings',
              tooltip: 'Manage RSS sources and preferences',
            ),
          ],
        ),
      ),
    );
  }

  /// Builds an icon with optional badge for unread count
  Widget _buildIconWithBadge({
    required IconData icon,
    required IconData activeIcon,
    required bool isActive,
    required ColorScheme colorScheme,
    int? badgeCount,
  }) {
    final iconWidget = Icon(isActive ? activeIcon : icon, size: 24);

    // If no badge count or count is 0, return plain icon
    if (badgeCount == null || badgeCount <= 0) {
      return iconWidget;
    }

    // Return icon with badge
    return Stack(
      clipBehavior: Clip.none,
      children: [
        iconWidget,
        Positioned(
          right: -8,
          top: -4,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: colorScheme.error,
              borderRadius: BorderRadius.circular(10),
            ),
            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
            child: Text(
              badgeCount > 99 ? '99+' : badgeCount.toString(),
              style: TextStyle(
                color: colorScheme.onError,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }
}
