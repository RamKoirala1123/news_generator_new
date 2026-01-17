import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';

/// Splash Screen - Branded app launch experience with RSS feed initialization
///
/// Displays full-screen branded splash with animated logo while performing:
/// - Facebook authentication status check
/// - RSS source preferences loading
/// - Cached news content fetching
/// - Swipe gesture controller preparation
///
/// Navigation logic:
/// - Authenticated users with RSS sources → Home Screen
/// - New users → Settings Screen for initial setup
/// - Users needing Facebook → Facebook Connection Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  bool _isInitializing = true;
  bool _hasError = false;
  String _errorMessage = '';

  // Mock initialization states
  bool _isFacebookAuthenticated = false;
  bool _hasRssSourcesConfigured = false;
  int _cachedNewsCount = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  /// Setup logo scale and fade animations
  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
  }

  /// Initialize app with RSS feeds and authentication checks
  Future<void> _initializeApp() async {
    try {
      setState(() {
        _isInitializing = true;
        _hasError = false;
      });

      // Simulate checking Facebook authentication status
      await Future.delayed(const Duration(milliseconds: 800));
      _isFacebookAuthenticated = await _checkFacebookAuth();

      // Simulate loading RSS source preferences
      await Future.delayed(const Duration(milliseconds: 600));
      _hasRssSourcesConfigured = await _loadRssPreferences();

      // Simulate fetching cached news content
      await Future.delayed(const Duration(milliseconds: 700));
      _cachedNewsCount = await _loadCachedNews();

      // Simulate preparing swipe gesture controllers
      await Future.delayed(const Duration(milliseconds: 400));
      await _prepareSwipeControllers();

      setState(() => _isInitializing = false);

      // Navigate based on initialization results
      await Future.delayed(const Duration(milliseconds: 500));
      _navigateToNextScreen();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to initialize app. Please try again.';
        _isInitializing = false;
      });
    }
  }

  /// Check Facebook authentication status
  Future<bool> _checkFacebookAuth() async {
    // Mock implementation - returns true for authenticated users
    // In production, this would check actual Facebook SDK auth status
    return true;
  }

  /// Load RSS source preferences from local storage
  Future<bool> _loadRssPreferences() async {
    // Mock implementation - returns true if user has configured sources
    // In production, this would load from SharedPreferences or local database
    return true;
  }

  /// Load cached news content from local storage
  Future<int> _loadCachedNews() async {
    // Mock implementation - returns count of cached news articles
    // In production, this would query SQLite database for cached articles
    return 25;
  }

  /// Prepare swipe gesture controllers
  Future<void> _prepareSwipeControllers() async {
    // Mock implementation - initializes gesture recognizers
    // In production, this would setup AnimationController for swipe gestures
    await Future.delayed(const Duration(milliseconds: 200));
  }

  /// Navigate to appropriate screen based on initialization results
  void _navigateToNextScreen() {
    if (!_isFacebookAuthenticated) {
      // User needs Facebook connection
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushReplacementNamed('/facebook-connection-screen');
    } else if (!_hasRssSourcesConfigured) {
      // New user needs RSS setup
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushReplacementNamed('/settings-screen');
    } else {
      // Authenticated user with configured sources → Home
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushReplacementNamed('/home-screen');
    }
  }

  /// Retry initialization on error
  void _retryInitialization() {
    _initializeApp();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    // Set system UI overlay style for branded experience
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: theme.colorScheme.primary,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withValues(alpha: 0.8),
              theme.colorScheme.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: _hasError
              ? _buildErrorView(theme)
              : _buildSplashContent(theme),
        ),
      ),
    );
  }

  /// Build main splash content with animated logo
  Widget _buildSplashContent(ThemeData theme) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),

        // Animated logo with scale effect
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(opacity: _fadeAnimation.value, child: child),
            );
          },
          child: _buildAppLogo(theme),
        ),

        SizedBox(height: 8.h),

        // App name with Nepali news theme
        FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            'NepalNewsSwipe',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
            ),
          ),
        ),

        SizedBox(height: 2.h),

        // Tagline
        FadeTransition(
          opacity: _fadeAnimation,
          child: Text(
            'Swipe. Read. Share.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w400,
            ),
          ),
        ),

        const Spacer(flex: 2),

        // Loading indicator with initialization status
        if (_isInitializing) _buildLoadingIndicator(theme),

        SizedBox(height: 4.h),
      ],
    );
  }

  /// Build app logo with Nepali news theme
  Widget _buildAppLogo(ThemeData theme) {
    return Container(
      width: 32.w,
      height: 32.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6.w),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Newspaper icon
          CustomIconWidget(
            iconName: 'newspaper',
            size: 12.w,
            color: theme.colorScheme.primary,
          ),
          SizedBox(height: 1.h),
          // Nepal flag colors accent
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 3.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC143C), // Nepal flag red
                  borderRadius: BorderRadius.circular(1.w),
                ),
              ),
              SizedBox(width: 1.w),
              Container(
                width: 3.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: const Color(0xFF003893), // Nepal flag blue
                  borderRadius: BorderRadius.circular(1.w),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build loading indicator with RSS feed initialization progress
  Widget _buildLoadingIndicator(ThemeData theme) {
    return Column(
      children: [
        SizedBox(
          width: 8.w,
          height: 8.w,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          'Initializing RSS feeds...',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  /// Build error view with retry option
  Widget _buildErrorView(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error icon
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'error_outline',
                  size: 12.w,
                  color: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 3.h),

            // Error message
            Text(
              _errorMessage,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 4.h),

            // Retry button
            ElevatedButton(
              onPressed: _retryInitialization,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: theme.colorScheme.primary,
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3.w),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: 'refresh',
                    size: 5.w,
                    color: theme.colorScheme.primary,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'Retry',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
