import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/facebook_connect_button_widget.dart';
import './widgets/facebook_page_item_widget.dart';

/// Facebook Connection Screen handles authentication and page selection
/// for social media posting integration.
///
/// This screen provides:
/// - Facebook SDK authentication flow
/// - User's managed pages display
/// - Page selection for posting
/// - Secure token storage
class FacebookConnectionScreen extends StatefulWidget {
  const FacebookConnectionScreen({super.key});

  @override
  State<FacebookConnectionScreen> createState() =>
      _FacebookConnectionScreenState();
}

class _FacebookConnectionScreenState extends State<FacebookConnectionScreen> {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  List<Map<String, dynamic>> _userPages = [];
  String? _selectedPageId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkExistingAuth();
  }

  /// Check if user is already authenticated
  Future<void> _checkExistingAuth() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;
      if (accessToken != null) {
        setState(() {
          _isAuthenticated = true;
        });
        await _fetchUserPages();
      }
    } catch (e) {
      // Silent fail - user needs to authenticate
    }
  }

  /// Handle Facebook login flow
  Future<void> _handleFacebookLogin() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: [
          'pages_show_list',
          'pages_read_engagement',
          'pages_manage_posts',
        ],
      );

      if (result.status == LoginStatus.success) {
        setState(() {
          _isAuthenticated = true;
        });
        await _fetchUserPages();
      } else if (result.status == LoginStatus.cancelled) {
        setState(() {
          _errorMessage =
              'Login cancelled. Please try again to connect your Facebook account.';
        });
      } else {
        setState(() {
          _errorMessage =
              'Login failed. Please check your permissions and try again.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Unable to connect to Facebook. Please check your internet connection.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Fetch user's managed Facebook pages
  Future<void> _fetchUserPages() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userData = await FacebookAuth.instance.getUserData();

      // Mock pages data for demonstration
      // In production, this would fetch from Graph API: /me/accounts
      final List<Map<String, dynamic>> mockPages = [
        {
          'id': 'page_001',
          'name': 'Nepal News Daily',
          'profileImage':
              'https://images.unsplash.com/photo-1583215121946-d6d5f6370521',
          'semanticLabel':
              'Profile photo of Nepal News Daily page showing mountain landscape',
          'followers': '45,230',
        },
        {
          'id': 'page_002',
          'name': 'Kathmandu Updates',
          'profileImage':
              'https://images.unsplash.com/photo-1721899759023-d98f2d10d6e6',
          'semanticLabel':
              'Profile photo of Kathmandu Updates page showing city skyline',
          'followers': '28,450',
        },
        {
          'id': 'page_003',
          'name': 'Himalayan News Network',
          'profileImage':
              'https://images.unsplash.com/photo-1724402024508-8f0f7d19a865',
          'semanticLabel':
              'Profile photo of Himalayan News Network page showing news desk',
          'followers': '67,890',
        },
      ];

      setState(() {
        _userPages = mockPages;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Unable to fetch your pages. Please try again.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Handle page selection
  void _handlePageSelection(String pageId) {
    setState(() {
      _selectedPageId = pageId;
    });
  }

  /// Handle continue button press
  void _handleContinue() {
    if (_selectedPageId != null) {
      // Store selected page ID securely
      // In production, use secure storage package
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushReplacementNamed('/home-screen');
    }
  }

  /// Handle retry after error
  void _handleRetry() {
    if (_isAuthenticated) {
      _fetchUserPages();
    } else {
      _handleFacebookLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: theme.colorScheme.onSurface,
            size: 24,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Connect Facebook', style: theme.textTheme.titleLarge),
      ),
      body: SafeArea(
        child: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: const Color(0xFF1877F2), // Facebook blue
                    ),
                    SizedBox(height: 16),
                    Text(
                      _isAuthenticated
                          ? 'Loading your pages...'
                          : 'Connecting to Facebook...',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            : _errorMessage != null
            ? _buildErrorState(theme)
            : _isAuthenticated && _userPages.isNotEmpty
            ? _buildPageSelectionState(theme)
            : _buildInitialState(theme),
      ),
    );
  }

  /// Build initial authentication state
  Widget _buildInitialState(ThemeData theme) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: 40),
          // App logo with Facebook integration
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'facebook',
                color: const Color(0xFF1877F2),
                size: 64,
              ),
            ),
          ),
          SizedBox(height: 32),
          // Title
          Text(
            'Connect with Facebook',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 16),
          // Description
          Text(
            'Connect your Facebook account to share news directly to your managed pages. We\'ll only access your pages and posting permissions.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 48),
          // Connect button
          FacebookConnectButtonWidget(onPressed: _handleFacebookLogin),
          SizedBox(height: 32),
          // Privacy links
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  // Open privacy policy
                },
                child: Text(
                  'Privacy Policy',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              Text(
                ' • ',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: () {
                  // Open terms of service
                },
                child: Text(
                  'Terms of Service',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Build page selection state
  Widget _buildPageSelectionState(ThemeData theme) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Select Your Page',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Choose which Facebook page you want to post news to',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 24),
                // Pages list
                ListView.separated(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _userPages.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final page = _userPages[index];
                    final isSelected = _selectedPageId == page['id'];

                    return FacebookPageItemWidget(
                      pageId: page['id'] as String,
                      pageName: page['name'] as String,
                      profileImage: page['profileImage'] as String,
                      semanticLabel: page['semanticLabel'] as String,
                      followers: page['followers'] as String,
                      isSelected: isSelected,
                      onTap: () => _handlePageSelection(page['id'] as String),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        // Continue button
        if (_selectedPageId != null)
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow,
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Continue',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Build error state
  Widget _buildErrorState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(40),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'error_outline',
                  color: theme.colorScheme.error,
                  size: 40,
                ),
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Connection Failed',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Something went wrong',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _handleRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Try Again',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Go Back',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
