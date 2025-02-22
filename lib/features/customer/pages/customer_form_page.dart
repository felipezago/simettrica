import 'dart:convert';

import 'package:extended_masked_text/extended_masked_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/features/customer/pages/customer_gallery_page.dart';
import 'package:simettrica/features/symmetry/pages/symmetry_analyzer.dart';
import 'package:simettrica/features/customer/providers/customer.provider.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/tools/ads.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';

class CustomerFormPage extends StatefulWidget {
  final Customer? customer;

  const CustomerFormPage({super.key, this.customer});

  @override
  State<CustomerFormPage> createState() => _CustomerFormPageState();
}

class _CustomerFormPageState extends State<CustomerFormPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final MaskedTextController _phoneController =
      MaskedTextController(mask: '(00) 00000-0000');

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool get isCreate => widget.customer == null;

  String? profilePicture;

  bool isPremium = false;

  @override
  void initState() {
    super.initState();

    if (!isCreate && widget.customer != null) {
      _nameController.text = widget.customer!.name;
      _phoneController.text = widget.customer!.phone ?? "";
      _notesController.text = widget.customer!.notes ?? "";
      profilePicture = widget.customer!.profilePicture;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void createOrUpdateCustomer(CustomerProvider customerProvider) async {
    if (!mounted) return;
    if (formKey.currentState == null) return;
    if (!formKey.currentState!.validate()) return;

    final AppLocalizations? t = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final loaderOverlay = context.loaderOverlay;

    Customer customer;
    if (isCreate) {
      customer = Customer(
        name: _nameController.text,
        phone: _phoneController.text,
        notes: _notesController.text,
        profilePicture: profilePicture,
      );
    } else {
      customer = widget.customer!.copyWith(
        name: _nameController.text,
        phone: _phoneController.text,
        notes: _notesController.text,
        profilePicture: profilePicture,
      );
    }

    loaderOverlay.show();
    String? error = await customerProvider.createOrUpdate(customer);
    loaderOverlay.hide();

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    messenger.showSnackBar(
      getSuccessSnackBar(isCreate ? t!.customerCreated : t!.customerUpdated),
    );
    navigator.pop({'needsUpdate': true});
  }

  void _deleteCustomer(CustomerProvider customerProvider) async {
    if (!mounted) return null;

    final AppLocalizations? localization = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    String? error;

    if (widget.customer?.uid != null) {
      await customerProvider.delete(widget.customer!.uid!);
    } else {
      error = localization!.invalidCustomer;
    }

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return null;
    }

    messenger.showSnackBar(getSuccessSnackBar(localization!.customerRemoved));
    navigator.pop({'needsUpdate': true});
  }

  void deleteCustomer(CustomerProvider customerProvider) async {
    final AppLocalizations? localization = AppLocalizations.of(context);

    final navContext = await showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Text(
          localization!.confirmation,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        content: Text(
          localization.confirmRemoveCustomer,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: Text(
              localization.cancel,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => _deleteCustomer(customerProvider),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: Text(
              localization.yes,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onError,
              ),
            ),
          ),
        ],
      ),
    );
    if (navContext != null && mounted) {
      Navigator.of(context).pop(navContext);
    }
  }

  ImageProvider? getProfilePicture() {
    if (profilePicture == null) {
      return AssetImage("assets/blank_avatar.png");
    }

    return Image.memory(
      base64Decode(profilePicture!),
      fit: BoxFit.fitHeight,
    ).image;
  }

  uploadProfilePicture() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      String newPic = base64Encode(await pickedFile.readAsBytes());
      setState(() => profilePicture = newPic);
    }
  }

  refreshProfilePicture() {
    setState(() => profilePicture = widget.customer?.profilePicture);
  }

  Future<void> startSymmetry() async {
    final UserProvider userProvider = context.read<UserProvider>();
    final bool canUse = await userProvider.canUse();
    final bool isRewarded = await userProvider.isRewarded();
    if (!mounted) return;
    if (!canUse) {
      return await showLimitExceededDialog(
        context,
        isRewarded: isRewarded,
        onRewarded: () {
          userProvider.setRewarded();
          Navigator.of(context).pushReplacement(
            SlideRightRoute(
              page: SymmetryAnalyzer(customer: widget.customer),
            ),
          );
        },
      );
    }

    if (!isPremium) {
      return await showIntersitialAd(
        context,
        onAdClosed: () {
          if (context.mounted) {
            navigateToSymmetry(
              context,
              customer: widget.customer,
            );
          }
        },
      );
    }
    navigateToSymmetry(context, customer: widget.customer);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final CustomerProvider customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    isPremium = !context.read<UserProvider>().isRegularUser;

    return Scaffold(
      appBar: DefaultAppBar(
        title:
            "${isCreate ? localization!.newStr("") : ""} ${localization!.customer}",
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const SizedBox(height: 24),
              SizedBox(
                height: 150,
                child: Center(
                  child: CircleAvatar(
                    radius: 58,
                    backgroundImage: getProfilePicture(),
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: uploadProfilePicture,
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.white,
                              child: Icon(
                                profilePicture == null ? Icons.add : Icons.edit,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                        ),
                        Visibility(
                          visible:
                              profilePicture != widget.customer?.profilePicture,
                          child: GestureDetector(
                            onTap: refreshProfilePicture,
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: Colors.white,
                                child: Icon(
                                  Icons.refresh,
                                  color: Theme.of(context).colorScheme.primary,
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
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _nameController,
                            label: localization.name,
                            required: isCreate,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _phoneController,
                            label: localization.phone,
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.only(top: 20),
                          child: DefaultTextFormField(
                            controller: _notesController,
                            label: localization.notes,
                            maxLines: 4,
                            inputAction: TextInputAction.done,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Visibility(
                              visible: !isCreate,
                              child: Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      deleteCustomer(customerProvider),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: colorScheme.surface,
                                    padding: const EdgeInsets.fromLTRB(
                                        20, 10, 20, 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10.0),
                                      side: BorderSide(
                                          color: colorScheme.primary),
                                    ),
                                  ),
                                  label: Text(
                                    localization.delete,
                                    style: TextStyle(color: colorScheme.error),
                                  ),
                                  icon: Icon(
                                    Iconsax.trash,
                                    color: colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                            if (!isCreate) const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    createOrUpdateCustomer(customerProvider),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: colorScheme.surface,
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                    side:
                                        BorderSide(color: colorScheme.primary),
                                  ),
                                ),
                                label: Text(
                                  localization.save,
                                  style: TextStyle(color: Colors.green),
                                ),
                                icon: Icon(
                                  Iconsax.verify,
                                  color: Colors.green,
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
            ],
          ),
        ),
      ),
      floatingActionButton: isCreate
          ? null
          : SpeedDial(
              icon: Icons.more_vert,
              activeIcon: Icons.close,
              spacing: 3,
              childPadding: const EdgeInsets.all(5),
              spaceBetweenChildren: 8,
              children: [
                SpeedDialChild(
                  child: const Icon(Iconsax.camera),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  labelBackgroundColor: colorScheme.primary,
                  label: localization.symmetry,
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                  onTap: startSymmetry,
                ),
                SpeedDialChild(
                  label: localization.gallery,
                  labelStyle: Theme.of(context).textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onPrimary,
                      ),
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  labelBackgroundColor: colorScheme.primary,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Iconsax.gallery),
                      Visibility(
                        visible: !isPremium,
                        child: Positioned(
                          top: -20,
                          right: -15,
                          child: Icon(
                            FontAwesomeIcons.lock,
                            size: 20,
                            color: Colors.redAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  onTap: () async {
                    if (!isPremium) {
                      /*await showModalBottomSheet(
                        useRootNavigator: true,
                        isDismissible: true,
                        isScrollControlled: true,
                        shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(25.0)),
                        ),
                        context: context,
                        builder: (BuildContext context) {
                          return StatefulBuilder(builder: (BuildContext context,
                              StateSetter setModalState) {
                            return PaywallView(
                              displayCloseButton: true,
                              onDismiss: () => Navigator.of(context).pop(),
                            );
                          });
                        },
                      );*/
                      RevenueCatUI.presentPaywall(displayCloseButton: true);
                    } else {
                      Navigator.of(context).push(
                        SlideRightRoute(
                          page: CustomerGalleryPage(
                            customer: widget.customer!,
                          ),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
    );
  }
}
