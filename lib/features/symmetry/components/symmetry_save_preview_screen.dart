import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/enums/image_quality.dart';
import 'package:simettrica/core/tools/payment.dart';
import 'package:simettrica/core/tools/ads.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class SymmetrySavePreviewScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final Customer? customer;
  final bool isPremiumUser;
  final bool initialSaveInGallery;
  final bool initialSaveInCloud;
  final ImageQuality initialQuality;
  final VoidCallback onCancel;
  final Function(bool saveInGallery, bool saveInCloud, ImageQuality quality) onSave;
  final Widget Function(Customer customer, {bool readOnly}) getProfilePicture;

  const SymmetrySavePreviewScreen({
    super.key,
    required this.imageBytes,
    required this.customer,
    required this.isPremiumUser,
    required this.initialSaveInGallery,
    required this.initialSaveInCloud,
    required this.initialQuality,
    required this.onCancel,
    required this.onSave,
    required this.getProfilePicture,
  });

  @override
  State<SymmetrySavePreviewScreen> createState() => _SymmetrySavePreviewScreenState();
}

class _SymmetrySavePreviewScreenState extends State<SymmetrySavePreviewScreen>
    with TickerProviderStateMixin {
  late bool saveInGallery;
  late bool saveInCloud;
  late ImageQuality quality;
  bool _showControls = true;
  bool _hasWatchedAdForQuality = false;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    saveInGallery = widget.initialSaveInGallery;
    saveInCloud = widget.initialSaveInCloud;
    quality = widget.initialQuality;

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Image with InteractiveViewer for zoom/pan
          Center(
            child: GestureDetector(
              onTap: _toggleControls,
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 3.0,
                child: Image.memory(
                  widget.imageBytes,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          // Full screen hint indicator
          if (_showControls)
            Positioned(
              top: 100,
              right: 20,
              child: AnimatedOpacity(
                opacity: _showControls ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(160),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withAlpha(100),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.fullscreen,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        localization!.tapToEnlarge,
                        style: textTheme.bodySmall!.copyWith(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Top controls overlay
          AnimatedOpacity(
            opacity: _showControls ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    // Back button
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(100),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white, size: 28),
                        onPressed: widget.onCancel,
                      ),
                    ),
                    const Spacer(),
                    // Title
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(150),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        localization!.preview,
                        style: textTheme.titleMedium!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Spacer to balance the layout
                    const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),

          // Bottom controls overlay
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            bottom: _showControls ? 0 : -300,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withAlpha(180),
                    Colors.black.withAlpha(100),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Customer info if available
                        if (widget.customer != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.black.withAlpha(160),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.white.withAlpha(120),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                widget.getProfilePicture(widget.customer!, readOnly: true),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.customer!.name,
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Save options
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(180),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.white.withAlpha(120),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title
                              Row(
                                children: [
                                  Icon(
                                    FontAwesomeIcons.download,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    localization.downloadPreferences,
                                    style: textTheme.titleMedium!.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // Gallery option
                              _buildCheckboxOption(
                                value: saveInGallery,
                                label: localization.phoneGallery,
                                icon: Icons.photo_library,
                                enabled: true,
                                onChanged: (value) => setState(() => saveInGallery = value ?? false),
                                textTheme: textTheme,
                              ),

                              const SizedBox(height: 12),

                              // Cloud option
                              if (widget.customer != null)
                                _buildCheckboxOption(
                                  value: saveInCloud,
                                  label: localization.customerGallery,
                                  icon: FontAwesomeIcons.cloud,
                                  enabled: widget.isPremiumUser,
                                  locked: !widget.isPremiumUser,
                                  onChanged: (value) => setState(() => saveInCloud = value ?? false),
                                  textTheme: textTheme,
                                ),

                              const SizedBox(height: 16),

                              // Quality selector
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        FontAwesomeIcons.imagePortrait,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        localization.imgQuality,
                                        style: textTheme.bodyMedium!.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: (widget.isPremiumUser || _hasWatchedAdForQuality)
                                            ? Colors.black.withAlpha(120)
                                            : Colors.grey.withAlpha(100),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: (widget.isPremiumUser || _hasWatchedAdForQuality)
                                              ? Colors.white.withAlpha(150)
                                              : Colors.grey.withAlpha(150),
                                          ),
                                        ),
                                        child: DropdownButton<ImageQuality>(
                                          value: quality,
                                          underline: const SizedBox(),
                                          dropdownColor: Colors.black87,
                                          style: textTheme.bodySmall!.copyWith(
                                            color: Colors.white,
                                          ),
                                          items: ImageQuality.values.map((q) {
                                            return DropdownMenuItem<ImageQuality>(
                                              value: q,
                                              child: Text(q.getName(context)),
                                            );
                                          }).toList(),
                                          onChanged: (widget.isPremiumUser || _hasWatchedAdForQuality)
                                            ? (value) => setState(() => quality = value ?? ImageQuality.low)
                                            : null,
                                        ),
                                      ),
                                      if (!widget.isPremiumUser && !_hasWatchedAdForQuality)
                                        Padding(
                                          padding: const EdgeInsets.only(left: 8),
                                          child: Icon(
                                            FontAwesomeIcons.lock,
                                            size: 14,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                    ],
                                  ),
                                  
                                  // Watch ad button for high quality
                                  if (!widget.isPremiumUser && !_hasWatchedAdForQuality)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: () async {
                                            await loadAndShowRewardedAd(
                                              context,
                                              onRewarded: () {
                                                setState(() {
                                                  _hasWatchedAdForQuality = true;
                                                  quality = ImageQuality.high;
                                                });
                                              },
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green.withAlpha(180),
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(vertical: 10),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          icon: Icon(FontAwesomeIcons.play, size: 14),
                                          label: Text(
                                            localization.watchAdForHighQuality,
                                            style: textTheme.bodySmall!.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Premium upgrade info for non-premium users
                        if (!widget.isPremiumUser)
                          Container(
                            margin: const EdgeInsets.only(top: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(25),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Colors.orange.withAlpha(100),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      FontAwesomeIcons.circleInfo,
                                      color: Colors.orange,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: textTheme.bodySmall!.copyWith(
                                            color: Colors.white.withAlpha(200),
                                          ),
                                          children: [
                                            TextSpan(text: localization.previewInfo1),
                                            WidgetSpan(
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                                child: Icon(
                                                  FontAwesomeIcons.lock,
                                                  size: 12,
                                                  color: Colors.orange,
                                                ),
                                              ),
                                            ),
                                            TextSpan(text: localization.previewInfo2),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final userProvider = Provider.of<UserProvider>(context, listen: false);
                                      
                                      AnalyticsService.logUserEngagement(
                                        action: 'symmetry_analyzer',
                                        category: 'monetization',
                                      );

                                      final Offering? offering = await getOffering(
                                        context: context,
                                        indicationCode: userProvider.user?.indicationCode,
                                      );

                                      final PaywallResult result = await RevenueCatUI.presentPaywall(
                                        displayCloseButton: true,
                                        offering: offering,
                                      );

                                      if (result == PaywallResult.purchased ||
                                          result == PaywallResult.restored) {
                                        await AnalyticsService.logPremiumUpgrade(
                                          source: 'symmetry_analyzer',
                                        );
                                        await userProvider.checkUserPermission();
                                        
                                        // Refresh the screen
                                        if (mounted) {
                                          Navigator.of(context).pop();
                                          // The parent will refresh and show the updated screen
                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    icon: Icon(FontAwesomeIcons.crown, size: 16),
                                    label: Text(
                                      localization.findOutMore,
                                      style: textTheme.bodyMedium!.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(height: 20),

                        // Action buttons
                        Row(
                          children: [
                            // Cancel button
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: widget.onCancel,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white.withAlpha(50),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: Colors.white.withAlpha(100)),
                                  ),
                                ),
                                icon: const Icon(Icons.close, size: 20),
                                label: Text(
                                  localization.cancel,
                                  style: textTheme.titleSmall!.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Save button
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: () => widget.onSave(saveInGallery, saveInCloud, quality),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(FontAwesomeIcons.check, size: 18),
                                label: Text(
                                  localization.done,
                                  style: textTheme.titleSmall!.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxOption({
    required bool value,
    required String label,
    required IconData icon,
    required bool enabled,
    bool locked = false,
    required ValueChanged<bool?> onChanged,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: enabled ? onChanged : null,
            side: BorderSide(
              color: enabled ? Colors.white : Colors.grey,
              width: 2,
            ),
            activeColor: Colors.white,
            checkColor: Colors.black,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 8),
          Icon(
            icon,
            color: enabled ? Colors.white : Colors.grey,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyMedium!.copyWith(
                color: enabled ? Colors.white : Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (locked)
            Icon(
              FontAwesomeIcons.lock,
              size: 14,
              color: Colors.redAccent,
            ),
        ],
      ),
    );
  }
}