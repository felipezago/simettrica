import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:gal/gal.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/core/tools/ads.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/model/customer_image.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/customer/providers/customer_image.provider.dart';
import 'package:simettrica/features/customer/widgets/gallery_filter_bar.dart';

class CustomerGalleryPage extends StatefulWidget {
  final Customer customer;

  const CustomerGalleryPage({super.key, required this.customer});

  @override
  State<CustomerGalleryPage> createState() => _CustomerGalleryPageState();
}

class _CustomerGalleryPageState extends State<CustomerGalleryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CustomerImageProvider>(context, listen: false)
          .loadCustomerImages(widget.customer.uid!);
    });

    AnalyticsService.logScreenView(screenName: 'customer_gallery_page');
  }

  void openImageViewer(List<CustomerImage> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullscreenImageViewer(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return Scaffold(
      appBar: DefaultAppBar(
        backgroundColor: colorScheme.surface,
        title: localization.gallery,
      ),
      body: Consumer<CustomerImageProvider>(
        builder: (context, imageProvider, _) {
          return AnimatedSwitcher(
            duration: Duration(milliseconds: 300),
            child: () {
              if (imageProvider.state == LoadingState.loading) {
                return Center(child: CircularProgressIndicator());
              }

              if (imageProvider.state == LoadingState.error) {
                return _buildEmptyState(localization.noImgFound, Icons.error);
              }

              final groupedImages = imageProvider.groupedImages;

              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    GalleryFilterBar(
                      availableYears: CustomerImage.getAvailableYearsFromImages(
                        imageProvider.allImages,
                      ),
                      onFilter: (year, month) {
                        imageProvider.filterImages(year: year, month: month);
                      },
                    ),
                    const SizedBox(height: 16),
                    if (groupedImages.isEmpty) ...[
                      Spacer(),
                      _buildEmptyState(localization.noImgFound, Icons.image),
                    ],
                    Expanded(
                      child: ListView.builder(
                        itemCount: groupedImages.keys.length,
                        itemBuilder: (context, index) {
                          final monthYear = groupedImages.keys.elementAt(index);
                          final imagesForMonth = groupedImages[monthYear]!;

                          return Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Material(
                              color: colorScheme.surface,
                              elevation: 6,
                              shadowColor: colorScheme.shadow
                                  .withAlpha((0.25 * 255).toInt()),
                              borderRadius: BorderRadius.circular(16),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                splashColor: colorScheme.primary
                                    .withAlpha((0.1 * 255).toInt()),
                                highlightColor: colorScheme.primary
                                    .withAlpha((0.05 * 255).toInt()),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Color.alphaBlend(
                                      colorScheme.primaryContainer
                                          .withAlpha((0.08 * 255).toInt()),
                                      colorScheme.surface,
                                    ),
                                    border: Border.all(
                                      color: colorScheme.primary
                                          .withAlpha((0.25 * 255).toInt()),
                                      width: 1.2,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "$monthYear (${imagesForMonth.length})",
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: colorScheme.onSurface,
                                            ),
                                      ),
                                      Divider(
                                        height: 20,
                                        thickness: 1,
                                        color: colorScheme.primary
                                            .withAlpha((0.4 * 255).toInt()),
                                      ),
                                      GridView.builder(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: 3,
                                          crossAxisSpacing: 6,
                                          mainAxisSpacing: 6,
                                        ),
                                        itemCount: imagesForMonth.length,
                                        itemBuilder: (context, imgIndex) {
                                          final image =
                                              imagesForMonth[imgIndex];
                                          return GestureDetector(
                                            onTap: () => openImageViewer(
                                                imagesForMonth, imgIndex),
                                            child: Hero(
                                              tag: image.datetime
                                                  .toIso8601String(),
                                              child: Stack(
                                                children: [
                                                  ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(8),
                                                    child: Image.memory(
                                                      base64Decode(image.image),
                                                      fit: BoxFit.cover,
                                                    ),
                                                  ),
                                                  // Fullscreen indicator
                                                  Positioned(
                                                    top: 6,
                                                    right: 6,
                                                    child: Container(
                                                      padding: EdgeInsets.all(4),
                                                      decoration: BoxDecoration(
                                                        color: Colors.black.withOpacity(0.6),
                                                        borderRadius: BorderRadius.circular(12),
                                                      ),
                                                      child: Icon(
                                                        Icons.fullscreen,
                                                        color: Colors.white,
                                                        size: 16,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }(),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(String text, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: colorScheme.primary.withAlpha(150)),
          SizedBox(height: 12),
          Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: colorScheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class FullscreenImageViewer extends StatefulWidget {
  final List<CustomerImage> images;
  final int initialIndex;

  const FullscreenImageViewer({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullscreenImageViewer> createState() => _FullscreenImageViewerState();
}

class _FullscreenImageViewerState extends State<FullscreenImageViewer> {
  late PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
  }

  Future<void> _saveCurrentImage() async {
    final localization = AppLocalizations.of(context)!;
    
    // Show dialog asking user to watch ad for high-quality download
    final shouldProceed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        
        return AlertDialog(
          title: Text(localization.downloadImage ?? 'Download da Imagem'),
          backgroundColor: colorScheme.surface,
          content: Text(
            'Para fazer download da imagem em alta qualidade, assista a um anúncio recompensado.',
            style: textTheme.bodyMedium!.copyWith(
              color: colorScheme.onSurface,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
              ),
              icon: Icon(Icons.play_arrow),
              label: Text('Assistir Anúncio'),
            ),
          ],
        );
      },
    );

    if (shouldProceed != true) return;

    try {
      // Show rewarded ad first
      await loadAndShowRewardedAd(
        context,
        onRewarded: () async {
          // Proceed with download after ad is watched
          await _performImageDownload();
        },
      );
    } catch (e) {
      // If ad fails, still allow download
      await _performImageDownload();
    }
  }

  Future<void> _performImageDownload() async {
    try {
      final img = widget.images[_currentIndex];
      final bytes = base64Decode(img.image);

      // Salva na galeria
      await Gal.putImageBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(getSuccessSnackBar('Imagem salva com sucesso!'));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(getErrorSnackBar('Erro ao salvar imagem'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              onPageChanged: (index) => setState(() => _currentIndex = index),
              itemCount: widget.images.length,
              itemBuilder: (context, index) {
                final img = widget.images[index];
                return Hero(
                  tag:
                      "${img.datetime.toIso8601String()}-${widget.images.hashCode}",
                  child: InteractiveViewer(
                    child: Image.memory(
                      base64Decode(img.image),
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),

            // Botão fechar
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: IconButton(
                  icon: Icon(Icons.close, color: Colors.white, size: 28),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),

            // Botão salvar
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: IconButton(
                  onPressed: _saveCurrentImage,
                  icon: Icon(
                    Icons.download,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ),
            ),

            // Page indicator
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_currentIndex + 1} / ${widget.images.length}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
