import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/app_preferences_section_widget.dart';
import './widgets/facebook_settings_section_widget.dart';
import './widgets/rss_source_item_widget.dart';

/// Settings screen for managing RSS sources and app preferences
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock RSS sources data
  final List<Map<String, dynamic>> _rssSources = [
    {
      "id": 1,
      "name": "Kantipur Daily",
      "url": "https://kantipurdaily.com/rss",
      "favicon":
          "https://img.rocket.new/generatedImages/rocket_gen_img_175f27699-1765260333141.png",
      "lastUpdate": "2 hours ago",
      "isEnabled": true,
    },
    {
      "id": 2,
      "name": "The Himalayan Times",
      "url": "https://thehimalayantimes.com/rss",
      "favicon":
          "https://img.rocket.new/generatedImages/rocket_gen_img_1c89b0a7f-1767893447323.png",
      "lastUpdate": "3 hours ago",
      "isEnabled": true,
    },
    {
      "id": 3,
      "name": "Online Khabar",
      "url": "https://onlinekhabar.com/rss",
      "favicon":
          "https://img.rocket.new/generatedImages/rocket_gen_img_191628a73-1767382481650.png",
      "lastUpdate": "1 hour ago",
      "isEnabled": false,
    },
    {
      "id": 4,
      "name": "Setopati",
      "url": "https://setopati.com/rss",
      "favicon":
          "https://images.unsplash.com/photo-1504711331083-9c895941bf81?w=100&h=100&fit=crop",
      "lastUpdate": "4 hours ago",
      "isEnabled": true,
    },
    {
      "id": 5,
      "name": "Ratopati",
      "url": "https://ratopati.com/rss",
      "favicon":
          "https://images.unsplash.com/photo-1586339949916-3e9457bef6d3?w=100&h=100&fit=crop",
      "lastUpdate": "5 hours ago",
      "isEnabled": false,
    },
  ];

  // Mock connected Facebook page
  Map<String, dynamic>? _connectedPage = {
    "id": "123456789",
    "name": "Nepal News Hub",
    "followers": "25.4K",
  };

  // App preferences
  bool _notificationsEnabled = true;
  bool _offlineReadingEnabled = true;
  bool _isRefreshing = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            // Main content
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                child: SingleChildScrollView(
                  physics: AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16),

                      // RSS Sources Section
                      _buildRssSourcesSection(context),

                      SizedBox(height: 16),

                      // Facebook Settings Section
                      FacebookSettingsSectionWidget(
                        connectedPage: _connectedPage,
                        onChangePage: _handleChangePage,
                        onDisconnect: _handleDisconnect,
                      ),

                      SizedBox(height: 16),

                      // App Preferences Section
                      AppPreferencesSectionWidget(
                        notificationsEnabled: _notificationsEnabled,
                        offlineReadingEnabled: _offlineReadingEnabled,
                        onNotificationsToggle: (value) {
                          setState(() => _notificationsEnabled = value);
                        },
                        onOfflineReadingToggle: (value) {
                          setState(() => _offlineReadingEnabled = value);
                        },
                        onClearCache: _handleClearCache,
                      ),

                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(
              context,
              rootNavigator: true,
            ).pushReplacementNamed('/home-screen');
          }
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "Settings",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: _handleResetAll,
            icon: CustomIconWidget(
              iconName: 'refresh',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            label: Text("Reset All"),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRssSourcesSection(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "RSS Sources",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${_rssSources.where((s) => s["isEnabled"] == true).length} active",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // RSS source list
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _rssSources.length,
            itemBuilder: (context, index) {
              final source = _rssSources[index];
              return RssSourceItemWidget(
                source: source,
                isEnabled: source["isEnabled"] as bool,
                onToggle: (value) => _handleSourceToggle(index, value),
                onLongPress: () => _showSourceContextMenu(context, source),
              );
            },
          ),

          // Add RSS Source button
          InkWell(
            onTap: () {
              HapticFeedback.lightImpact();
              _showAddSourceDialog(context);
            },
            child: Container(
              padding: EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'add_circle_outline',
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    "Add RSS Source",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    // Simulate RSS feed status update
    await Future.delayed(Duration(seconds: 2));

    setState(() {
      _isRefreshing = false;
      // Update last update times
      for (var source in _rssSources) {
        source["lastUpdate"] = "Just now";
      }
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("RSS sources updated"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _handleSourceToggle(int index, bool value) {
    setState(() {
      _rssSources[index]["isEnabled"] = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? "${_rssSources[index]["name"]} enabled"
              : "${_rssSources[index]["name"]} disabled",
        ),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showSourceContextMenu(
    BuildContext context,
    Map<String, dynamic> source,
  ) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: CustomIconWidget(
                iconName: 'visibility',
                color: theme.colorScheme.primary,
                size: 24,
              ),
              title: Text("View Sample"),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("Opening sample from ${source["name"]}"),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'wifi',
                color: theme.colorScheme.primary,
                size: 24,
              ),
              title: Text("Test Connection"),
              onTap: () {
                Navigator.pop(context);
                _testConnection(source);
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'delete',
                color: theme.colorScheme.error,
                size: 24,
              ),
              title: Text(
                "Remove Source",
                style: TextStyle(color: theme.colorScheme.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _removeSource(source);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _testConnection(Map<String, dynamic> source) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text("Testing connection to ${source["name"]}..."),
          ],
        ),
      ),
    );

    Future.delayed(Duration(seconds: 2), () {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Connection successful!"),
          backgroundColor: Theme.of(context).colorScheme.tertiary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    });
  }

  void _removeSource(Map<String, dynamic> source) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Remove Source?"),
        content: Text(
          "Are you sure you want to remove ${source["name"]} from your RSS sources?",
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _rssSources.removeWhere((s) => s["id"] == source["id"]);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("${source["name"]} removed"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text("Remove"),
          ),
        ],
      ),
    );
  }

  void _showAddSourceDialog(BuildContext context) {
    final theme = Theme.of(context);
    final nameController = TextEditingController();
    final urlController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Add RSS Source"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Source Name",
                hintText: "e.g., My News Site",
                prefixIcon: CustomIconWidget(
                  iconName: 'label',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                labelText: "RSS Feed URL",
                hintText: "https://example.com/rss",
                prefixIcon: CustomIconWidget(
                  iconName: 'link',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              keyboardType: TextInputType.url,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  urlController.text.isNotEmpty) {
                setState(() {
                  _rssSources.add({
                    "id": _rssSources.length + 1,
                    "name": nameController.text,
                    "url": urlController.text,
                    "favicon":
                        "https://images.unsplash.com/photo-1586339949916-3e9457bef6d3?w=100&h=100&fit=crop",
                    "lastUpdate": "Just now",
                    "isEnabled": true,
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text("${nameController.text} added successfully"),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: Text("Add"),
          ),
        ],
      ),
    );
  }

  void _handleChangePage() {
    Navigator.of(
      context,
      rootNavigator: true,
    ).pushNamed('/facebook-connection-screen');
  }

  void _handleDisconnect() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Disconnect Facebook?"),
        content: Text(
          "You won't be able to post to your Facebook page until you reconnect.",
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _connectedPage = null);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Facebook page disconnected"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text("Disconnect"),
          ),
        ],
      ),
    );
  }

  void _handleClearCache() {
    // Cache clearing logic would go here
  }

  void _handleResetAll() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reset All Settings?"),
        content: Text(
          "This will reset all RSS sources and preferences to default values. This action cannot be undone.",
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                // Reset all sources to enabled
                for (var source in _rssSources) {
                  source["isEnabled"] = true;
                }
                // Reset preferences
                _notificationsEnabled = true;
                _offlineReadingEnabled = true;
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("All settings reset to defaults"),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            child: Text("Reset"),
          ),
        ],
      ),
    );
  }
}
