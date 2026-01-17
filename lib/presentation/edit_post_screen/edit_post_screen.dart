import 'dart:io';

import 'package:emoji_picker_flutter/emoji_picker_flutter.dart' as emoji;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/hashtag_suggestions_widget.dart';
import './widgets/image_section_widget.dart';
import './widgets/preview_card_widget.dart';
import './widgets/text_editor_widget.dart';
import 'widgets/hashtag_suggestions_widget.dart';
import 'widgets/image_section_widget.dart';
import 'widgets/preview_card_widget.dart';
import 'widgets/text_editor_widget.dart';

class EditPostScreen extends StatefulWidget {
  const EditPostScreen({super.key});

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final TextEditingController _postController = TextEditingController();
  final FocusNode _textFocusNode = FocusNode();
  final ImagePicker _imagePicker = ImagePicker();

  String? _selectedImagePath;
  bool _isPosting = false;
  bool _showEmojiPicker = false;
  bool _hasUnsavedChanges = false;
  int _characterCount = 0;

  // Mock news data passed from previous screen
  final Map<String, dynamic> _newsData = {
    "title": "Nepal's Economy Shows Strong Recovery in Q4 2025",
    "image": "https://images.unsplash.com/photo-1664728127623-69a462c76290",
    "semanticLabel":
        "Aerial view of Kathmandu valley with mountains in background during sunset",
    "source": "The Kathmandu Post",
    "publishedDate": "2026-01-15",
    "aiGeneratedPost":
        "🇳🇵 Great news for Nepal! Our economy is bouncing back stronger than ever in Q4 2025. GDP growth hits 5.2%, tourism sector thrives, and remittance inflows reach record highs. The future looks bright! 🌟\n\n#NepalEconomy #EconomicGrowth #Nepal2026 #Tourism #GDP",
  };

  final List<String> _suggestedHashtags = [
    "#NepalNews",
    "#Breaking",
    "#Kathmandu",
    "#Nepal2026",
    "#TrendingNow",
    "#MustRead",
    "#NepalUpdates",
    "#LocalNews",
  ];

  @override
  void initState() {
    super.initState();
    _postController.text = _newsData["aiGeneratedPost"] as String;
    _characterCount = _postController.text.length;
    _selectedImagePath = _newsData["image"] as String;

    _postController.addListener(() {
      setState(() {
        _characterCount = _postController.text.length;
        _hasUnsavedChanges = true;
      });
    });
  }

  @override
  void dispose() {
    _postController.dispose();
    _textFocusNode.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;

    final theme = Theme.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Unsaved Changes', style: theme.textTheme.titleLarge),
            content: Text(
              'You have unsaved changes. Do you want to discard them?',
              style: theme.textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'Cancel',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              TextButton(
                onPressed: () async {
                  await _saveDraft();
                  if (mounted) Navigator.of(context).pop(true);
                },
                child: Text(
                  'Save Draft',
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  'Discard',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _replaceImage() async {
    final theme = Theme.of(context);

    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 2.h),
              Text('Replace Image', style: theme.textTheme.titleLarge),
              SizedBox(height: 3.h),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text('Take Photo', style: theme.textTheme.bodyLarge),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'photo_library',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text(
                  'Choose from Gallery',
                  style: theme.textTheme.bodyLarge,
                ),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImage(ImageSource.gallery);
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        await _cropImage(pickedFile.path);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to pick image. Please try again.');
    }
  }

  Future<void> _cropImage(String imagePath) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imagePath,
        aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: Theme.of(context).colorScheme.primary,
            toolbarWidgetColor: Theme.of(context).colorScheme.onPrimary,
            initAspectRatio: CropAspectRatioPreset.ratio16x9,
            lockAspectRatio: false,
          ),
          IOSUiSettings(title: 'Crop Image', aspectRatioLockEnabled: false),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          _selectedImagePath = croppedFile.path;
          _hasUnsavedChanges = true;
        });
        HapticFeedback.lightImpact();
      }
    } catch (e) {
      _showErrorSnackBar('Failed to crop image. Please try again.');
    }
  }

  void _toggleEmojiPicker() {
    setState(() {
      _showEmojiPicker = !_showEmojiPicker;
      if (_showEmojiPicker) {
        _textFocusNode.unfocus();
      }
    });
  }

  void _onEmojiSelected(emoji.Emoji emojiObj) {
    final text = _postController.text;
    final selection = _postController.selection;
    final newText = text.replaceRange(
      selection.start,
      selection.end,
      emojiObj.emoji,
    );
    _postController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: selection.start + emojiObj.emoji.length,
      ),
    );
  }

  void _addHashtag(String hashtag) {
    final text = _postController.text;
    final newText = text.endsWith(' ') ? '$text$hashtag ' : '$text $hashtag ';
    _postController.text = newText;
    _postController.selection = TextSelection.collapsed(offset: newText.length);
    HapticFeedback.selectionClick();
  }

  Future<void> _postToFacebook() async {
    if (_isPosting) return;

    setState(() => _isPosting = true);

    try {
      // Simulate Facebook API call
      await Future.delayed(const Duration(seconds: 2));

      // Mock successful post
      HapticFeedback.mediumImpact();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'check_circle',
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                const Expanded(child: Text('Successfully posted to Facebook!')),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );

        // Return to home screen
        Navigator.of(
          context,
          rootNavigator: true,
        ).pushNamedAndRemoveUntil('/home-screen', (route) => false);
      }
    } catch (e) {
      _showErrorDialog();
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);
      }
    }
  }

  void _showErrorDialog() {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: theme.colorScheme.error,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Text('Posting Failed', style: theme.textTheme.titleLarge),
          ],
        ),
        content: Text(
          'Unable to post to Facebook. Please check your internet connection and try again.',
          style: theme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _postToFacebook();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDraft() async {
    try {
      // Simulate saving draft locally
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                CustomIconWidget(
                  iconName: 'save',
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                const Expanded(child: Text('Draft saved successfully')),
              ],
            ),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );

        setState(() => _hasUnsavedChanges = false);
      }
    } catch (e) {
      _showErrorSnackBar('Failed to save draft. Please try again.');
    }
  }

  void _shareToOtherPlatforms() async {
    try {
      await Share.share(
        _postController.text,
        subject: _newsData["title"] as String,
      );
    } catch (e) {
      _showErrorSnackBar('Failed to share. Please try again.');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'error_outline',
              color: Theme.of(context).colorScheme.onError,
              size: 20,
            ),
            SizedBox(width: 2.w),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCharacterLimitWarning =
        _characterCount > 4500; // 90% of 5000 char limit

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          leading: IconButton(
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop && mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
          title: Text('Edit Post', style: theme.textTheme.titleLarge),
          actions: [
            IconButton(
              icon: CustomIconWidget(
                iconName: 'share',
                color: theme.colorScheme.primary,
                size: 24,
              ),
              onPressed: _shareToOtherPlatforms,
              tooltip: 'Share to other platforms',
            ),
            SizedBox(width: 2.w),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    if (_showEmojiPicker) {
                      setState(() => _showEmojiPicker = false);
                    }
                  },
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Section
                        ImageSectionWidget(
                          imagePath: _selectedImagePath,
                          semanticLabel: _newsData["semanticLabel"] as String,
                          onReplaceImage: _replaceImage,
                        ),

                        SizedBox(height: 3.h),

                        // Text Editor Section
                        TextEditorWidget(
                          controller: _postController,
                          focusNode: _textFocusNode,
                          characterCount: _characterCount,
                          isWarning: isCharacterLimitWarning,
                          onEmojiTap: _toggleEmojiPicker,
                          isEnabled: !_isPosting,
                        ),

                        SizedBox(height: 3.h),

                        // Hashtag Suggestions
                        HashtagSuggestionsWidget(
                          hashtags: _suggestedHashtags,
                          onHashtagTap: _addHashtag,
                          isEnabled: !_isPosting,
                        ),

                        SizedBox(height: 3.h),

                        // Preview Card
                        PreviewCardWidget(
                          newsTitle: _newsData["title"] as String,
                          newsSource: _newsData["source"] as String,
                          postText: _postController.text,
                          imagePath: _selectedImagePath,
                          semanticLabel: _newsData["semanticLabel"] as String,
                        ),

                        SizedBox(height: 10.h),
                      ],
                    ),
                  ),
                ),
              ),

              // Emoji Picker
              if (_showEmojiPicker)
                SizedBox(
                  height: 35.h,
                  child: emoji.EmojiPicker(
                    onEmojiSelected: (category, emojiObj) =>
                        _onEmojiSelected(emojiObj),
                    config: emoji.Config(
                      height: 35.h,
                      checkPlatformCompatibility: true,
                      emojiViewConfig: emoji.EmojiViewConfig(
                        emojiSizeMax: 28.0,
                        backgroundColor: theme.colorScheme.surface,
                        columns: 7,
                      ),
                      skinToneConfig: const emoji.SkinToneConfig(),
                      categoryViewConfig: emoji.CategoryViewConfig(
                        iconColor: theme.colorScheme.onSurfaceVariant,
                        iconColorSelected: theme.colorScheme.primary,
                        backgroundColor: theme.colorScheme.surface,
                      ),
                      bottomActionBarConfig: emoji.BottomActionBarConfig(
                        backgroundColor: theme.colorScheme.surface,
                        buttonColor: theme.colorScheme.surface,
                        buttonIconColor: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),

              // Bottom Action Buttons
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.shadow,
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 6.h,
                      child: ElevatedButton(
                        onPressed: _isPosting ? null : _postToFacebook,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          disabledBackgroundColor: theme
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.3),
                        ),
                        child: _isPosting
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    theme.colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CustomIconWidget(
                                    iconName: 'facebook',
                                    color: theme.colorScheme.onPrimary,
                                    size: 20,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Post to Facebook',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    TextButton(
                      onPressed: _isPosting ? null : _saveDraft,
                      child: Text(
                        'Save Draft',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: _isPosting
                              ? theme.colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.5,
                                )
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}