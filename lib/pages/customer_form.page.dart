import 'dart:convert';

import 'package:extended_masked_text/extended_masked_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/model/customer.dart';
import 'package:simettrica/pages/customer_gallery_page.dart';
import 'package:simettrica/pages/symmetry_analyzer.page.dart';
import 'package:simettrica/provider/customer_provider.dart';
import 'package:simettrica/services/daily_usage_service.dart';
import 'package:simettrica/widgets/slide_route.dart';
import 'package:simettrica/widgets/text_input_field.dart';
import 'package:simettrica/widgets/utils.dart';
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
  final MaskedTextController _phoneController =
      MaskedTextController(mask: '(00) 00000-0000');

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final DailyUsageService dailyUsageService = DailyUsageService();

  bool get isCreate => widget.customer == null;

  String? profilePicture;

  bool isPremium = false;

  @override
  void initState() {
    super.initState();

    if (!isCreate) {
      _nameController.text = widget.customer!.name;
      _phoneController.text = widget.customer!.phone;
      profilePicture = widget.customer!.profilePicture;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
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
        profilePicture: profilePicture,
      );
    } else {
      customer = widget.customer!.copyWith(
        name: _nameController.text,
        phone: _phoneController.text,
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
        title: Text(localization!.confirmation),
        content: Text(localization.confirmRemoveCustomer),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(localization.cancel),
          ),
          ElevatedButton(
            onPressed: () => _deleteCustomer(customerProvider),
            child: Text(localization.yes),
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final CustomerProvider customerProvider =
        Provider.of<CustomerProvider>(context, listen: false);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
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
                                color: Colors.deepPurple,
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
                                  color: Colors.deepPurple,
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
                            required: isCreate,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    deleteCustomer(customerProvider),
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
                                  ),
                                ),
                                label: Text(
                                  localization.delete,
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                                icon: Icon(
                                  Iconsax.trash,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    createOrUpdateCustomer(customerProvider),
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10.0),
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
                  backgroundColor: Colors.deepPurple,
                  label: localization.symmetry,
                  onTap: () async {
                    final bool canUse = await dailyUsageService.canUse();
                    if (!context.mounted) return;
                    if (!canUse) {
                      await showRewardedAd(
                        context,
                        customer: widget.customer,
                      );
                      return;
                    }

                    await showIntersitialAd(
                      context,
                      onAdClosed: () {
                        if (mounted) {
                          Navigator.of(context).pushReplacement(
                            SlideRightRoute(
                              page: SymmetryAnalyzer(customer: widget.customer),
                            ),
                          );
                        }
                      },
                    );
                  },
                ),
                SpeedDialChild(
                  label: localization.gallery,
                  backgroundColor: Colors.deepPurple,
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
                  onTap: () {
                    if (!isPremium) return; // TODO: SEJA PREMIUM

                    Navigator.of(context).push(
                      SlideRightRoute(
                        page: CustomerGalleryPage(
                          customer: widget.customer!,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
