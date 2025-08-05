import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/enums/loading_state.dart';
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
  String? selectedYear;
  String? selectedMonth;
  Map<String, List<CustomerImage>> groupedImages = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final imageProvider =
          Provider.of<CustomerImageProvider>(context, listen: false);
      imageProvider.loadCustomerImages(widget.customer.uid!);
    });

    AnalyticsService.logScreenView(screenName: 'customer_gallery_page');
  }

  void showFullScreenImage(BuildContext context, String base64Image) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: InteractiveViewer(
            child: Image.memory(base64Decode(base64Image)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: colorScheme.brightness,
      ),
    );

    return Scaffold(
      appBar: DefaultAppBar(
        backgroundColor: colorScheme.surface,
        title: localization!.gallery,
      ),
      body: Consumer<CustomerImageProvider>(
        builder: (context, imageProvider, child) {
          if (imageProvider.state == LoadingState.loading) {
            return Center(child: CircularProgressIndicator());
          }

          if (imageProvider.state == LoadingState.error) {
            return Center(
              child: Text(
                localization.noImgFound,
                style:
                    textTheme.titleMedium!.copyWith(color: colorScheme.error),
              ),
            );
          }

          final groupedImages = imageProvider.groupedImages;

          return Container(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                const SizedBox(height: 10),
                GalleryFilterBar(
                  onFilter: (year, month) {
                    imageProvider.filterImages(year: year, month: month);
                  },
                  availableYears: CustomerImage.getAvailableYearsFromImages(
                    imageProvider.allImages,
                  ),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: groupedImages.isEmpty
                      ? Center(
                          child: Text(
                            localization.noImgFound,
                            style: textTheme.titleMedium!.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: groupedImages.keys.length,
                          itemBuilder: (context, index) {
                            final monthYear =
                                groupedImages.keys.elementAt(index);
                            final imagesForMonth = groupedImages[monthYear]!;

                            return Card(
                              color: colorScheme.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.0),
                                side: BorderSide(color: colorScheme.primary),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      monthYear,
                                      style: textTheme.titleMedium!.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    Divider(
                                      color: colorScheme.primary,
                                      height: 30,
                                    ),
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics: NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 4.0,
                                        mainAxisSpacing: 4.0,
                                      ),
                                      itemCount: imagesForMonth.length,
                                      itemBuilder: (context, index) {
                                        final image = imagesForMonth[index];
                                        return GestureDetector(
                                          onTap: () => showFullScreenImage(
                                            context,
                                            image.image,
                                          ),
                                          child: Image.memory(
                                            base64Decode(image.image),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
