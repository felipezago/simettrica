import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/enums/image_quality.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/core/tools/payment.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/ad_service.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class SymmetrySavePreviewScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final Customer? customer;
  final bool isPremiumUser;
  final bool initialSaveInGallery;
  final bool initialSaveInCloud;
  final ImageQuality initialQuality;
  final VoidCallback? onRewarded;
  final bool hasWatchedAdForQuality;
  final Function(bool saveInGallery, bool saveInCloud, ImageQuality quality)
      onSave;
  final Widget Function(Customer customer, {bool readOnly}) getProfilePicture;

  const SymmetrySavePreviewScreen({
    super.key,
    required this.imageBytes,
    required this.customer,
    required this.isPremiumUser,
    required this.initialSaveInGallery,
    required this.initialSaveInCloud,
    required this.initialQuality,
    required this.onSave,
    required this.getProfilePicture,
    this.onRewarded,
    this.hasWatchedAdForQuality = false,
  });

  @override
  State<SymmetrySavePreviewScreen> createState() =>
      _SymmetrySavePreviewScreenState();
}

class _SymmetrySavePreviewScreenState extends State<SymmetrySavePreviewScreen> {
  late bool saveInGallery;
  late bool saveInCloud;
  late ImageQuality quality;
  bool _hasWatchedAdForQuality = false;

  @override
  void initState() {
    super.initState();
    saveInGallery = widget.initialSaveInGallery;
    saveInCloud = widget.initialSaveInCloud;
    quality = widget.initialQuality;
    _hasWatchedAdForQuality = widget.hasWatchedAdForQuality;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colorScheme.onSurface.withAlpha(102),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          localization!.confirmation,
                          style: textTheme.headlineSmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 1,
                      color: colorScheme.onSurface.withAlpha(76),
                    ),
                  ],
                ),
              ),

              // CONTEÚDO SCROLLÁVEL
              Flexible(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Customer info if available
                        if (widget.customer != null)
                          Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.only(bottom: 8),
                            color: colorScheme.surface,
                            child: Row(
                              children: [
                                widget.getProfilePicture(widget.customer!,
                                    readOnly: true),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.customer!.name,
                                    style: textTheme.bodyLarge!.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    FontAwesomeIcons.download,
                                    color: colorScheme.onSurface,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    localization.downloadPreferences,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Opções (responsivo: 2 colunas quando couber)
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final twoColumns =
                                      constraints.maxWidth >= 380;
                                  final List<Widget> tiles = [
                                    _buildCheckboxTile(
                                      context: context,
                                      label: localization.phoneGallery,
                                      icon: FontAwesomeIcons.solidImages,
                                      value: saveInGallery,
                                      enabled: true,
                                      locked: false,
                                      onChanged: (v) => setState(
                                          () => saveInGallery = v ?? false),
                                    ),
                                    if (widget.customer != null)
                                      _buildCheckboxTile(
                                        context: context,
                                        label: localization.customerGallery,
                                        icon: FontAwesomeIcons.cloud,
                                        value: saveInCloud,
                                        enabled: widget.isPremiumUser,
                                        locked: !widget.isPremiumUser,
                                        onChanged: (v) => setState(
                                            () => saveInCloud = v ?? false),
                                      ),
                                  ];

                                  if (twoColumns && tiles.length > 1) {
                                    return Row(
                                      children: [
                                        Expanded(child: tiles[0]),
                                        const SizedBox(width: 8),
                                        Expanded(child: tiles[1]),
                                      ],
                                    );
                                  }

                                  return Column(
                                    children: [
                                      tiles[0],
                                      if (tiles.length > 1)
                                        const SizedBox(height: 8),
                                      if (tiles.length > 1) tiles[1],
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Icon(
                                    FontAwesomeIcons.imagePortrait,
                                    color: colorScheme.onSurface,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    localization.imgQuality,
                                    style: textTheme.titleSmall!.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: (widget.isPremiumUser ||
                                              _hasWatchedAdForQuality)
                                          ? colorScheme.surface
                                          : colorScheme.surface.withAlpha(150),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: (widget.isPremiumUser ||
                                                _hasWatchedAdForQuality)
                                            ? colorScheme.primary
                                            : colorScheme.onSurface
                                                .withAlpha(150),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<ImageQuality>(
                                          value: quality,
                                          isDense: true,
                                          iconSize: 18,
                                          dropdownColor: colorScheme.surface,
                                          style: textTheme.bodySmall!.copyWith(
                                            color: colorScheme.onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          items: ImageQuality.values.map((q) {
                                            return DropdownMenuItem<
                                                ImageQuality>(
                                              value: q,
                                              child: Text(
                                                q.getName(context),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            );
                                          }).toList(),
                                          onChanged: (widget.isPremiumUser ||
                                                  _hasWatchedAdForQuality)
                                              ? (value) => setState(() =>
                                                  quality =
                                                      value ?? ImageQuality.low)
                                              : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (!widget.isPremiumUser &&
                                      !_hasWatchedAdForQuality)
                                    Padding(
                                      padding: const EdgeInsets.only(left: 6),
                                      child: Icon(
                                        FontAwesomeIcons.lock,
                                        size: 12,
                                        color: Colors.redAccent,
                                      ),
                                    ),
                                ],
                              ),

                              if (!widget.isPremiumUser &&
                                  !_hasWatchedAdForQuality)
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: () async {
                                        final bool rewarded =
                                            await AdService().showRewardedAd(
                                          context,
                                          placement:
                                              'symmetry_save_unlock_quality',
                                          onRewarded: () {
                                            setState(() {
                                              widget.onRewarded?.call();
                                              _hasWatchedAdForQuality = true;
                                              quality = ImageQuality.high;
                                            });
                                          },
                                        );

                                        if (!rewarded && context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            getErrorSnackBar(
                                                localization.errorLoadingAd),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            Colors.green.withAlpha(180),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                      icon: Icon(FontAwesomeIcons.video,
                                          size: 14),
                                      label: Text(
                                        localization.unlockHighQuality,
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
                        ),
                        // Premium upgrade info for non-premium users
                        if (!widget.isPremiumUser)
                          Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF958B52).withAlpha(30),
                                  Colors.orange.withAlpha(15),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF958B52).withAlpha(90),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(18),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.all(8),
                                      child: Image.asset(
                                        'assets/icon/dark_transparent.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            localization.watermarkInfoTitle,
                                            style:
                                                textTheme.labelLarge?.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            localization.watermarkInfoBody,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color: colorScheme.onSurface
                                                  .withAlpha(180),
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () async {
                                      final userProvider =
                                          Provider.of<UserProvider>(context,
                                              listen: false);

                                      AnalyticsService.logUserEngagement(
                                        action: 'symmetry_analyzer',
                                        category: 'monetization',
                                      );

                                      final Offering? offering =
                                          await getOffering(
                                        context: context,
                                        indicationCode:
                                            userProvider.user?.indicationCode,
                                      );

                                      final PaywallResult result =
                                          await RevenueCatUI.presentPaywall(
                                        displayCloseButton: true,
                                        offering: offering,
                                      );

                                      await AnalyticsService.logPaywallResult(
                                        source: 'symmetry_analyzer',
                                        result: result.name,
                                      );

                                      if (result == PaywallResult.purchased ||
                                          result == PaywallResult.restored) {
                                        await AnalyticsService
                                            .logPremiumUpgrade(
                                          source: 'symmetry_analyzer',
                                        );
                                        await userProvider
                                            .checkUserPermission();

                                        if (mounted && context.mounted) {
                                          Navigator.of(context).pop();
                                        }
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF958B52),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    icon: const Icon(FontAwesomeIcons.crown,
                                        size: 14),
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

                        const SizedBox(height: 12),

                        // Action buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                widget.onSave(
                                    saveInGallery, saveInCloud, quality);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon:
                                  const Icon(FontAwesomeIcons.check, size: 18),
                              label: Text(
                                localization.done,
                                style: textTheme.titleSmall!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxTile({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool value,
    required bool enabled,
    required bool locked,
    required ValueChanged<bool?> onChanged,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final bg = enabled ? colorScheme.surface : Colors.grey.withAlpha(100);
    final fg =
        enabled ? colorScheme.onSurface : colorScheme.onSurface.withAlpha(100);
    final borderColor = enabled ? colorScheme.primary : Colors.transparent;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: enabled ? onChanged : null,
        controlAffinity: ListTileControlAffinity.leading,
        secondary: Icon(icon, size: 16, color: fg),
        title: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (locked)
              const Icon(
                FontAwesomeIcons.lock,
                size: 12,
                color: Colors.redAccent,
              ),
          ],
        ),
      ),
    );
  }
}
