import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/data/model/user.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'package:simettrica/features/user/pages/confirm_delete_user_page.dart';
import 'package:simettrica/features/user/pages/update_email_page.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';
import 'package:simettrica/core/components/slide_route.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:simettrica/features/user/pages/email_verification_page.dart';
import 'package:simettrica/features/user/pages/login_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  UserProfile? profile;

  String? profilePicture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => refreshUser());
    AnalyticsService.logScreenView(screenName: 'profile_page');
  }

  Future<void> refreshUser() async {
    UserProvider userProvider = context.read<UserProvider>();

    await userProvider.refreshUser();
    profile = userProvider.user;
    _nameController.text = profile!.name ?? "";
    _emailController.text = profile!.email ?? "";
    profilePicture ??= profile!.profilePicture;
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void saveProfile() async {
    if (!mounted || profile == null) return;
    if (formKey.currentState == null) return;
    if (!formKey.currentState!.validate()) return;

    final AppLocalizations? localization = AppLocalizations.of(context);
    final UserProvider userProvider =
        Provider.of<UserProvider>(context, listen: false);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    UserProfile profileToSave = profile!.copyWith(
      name: _nameController.text,
      profilePicture: profilePicture,
    );

    String? error = await userProvider.update(profileToSave);
    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    messenger.showSnackBar(getSuccessSnackBar(localization!.profileUpdated));
    navigator.pop({'needsUpdate': true});
  }

  ImageProvider? getProfilePicture() {
    if (profilePicture == null) {
      return AssetImage("assets/blank_avatar.png");
    }

    return Image.memory(base64Decode(profilePicture!)).image;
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
    setState(() => profilePicture = profile?.profilePicture);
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

    final bool isAnonymous = context.read<UserProvider>().isAnonymous;
    if (isAnonymous) {
      return Scaffold(
        appBar: DefaultAppBar(
          title: localization!.profile,
          backgroundColor: colorScheme.surface,
        ),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.person_outline,
                    size: 64,
                    color: colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    localization.profileAnonymousTitle,
                    style: textTheme.titleMedium!
                        .copyWith(color: colorScheme.onSurface),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    localization.profileAnonymousBody,
                    style: textTheme.bodyMedium!.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7)),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context)
                        .push(SlideRightRoute(page: LoginPage())),
                    style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary),
                    icon: Icon(Icons.person_add, color: Colors.white),
                    label: Text(localization.register('pronominal')),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: DefaultAppBar(
        title: localization!.profile,
        backgroundColor: colorScheme.surface,
      ),
      body: Consumer<UserProvider>(builder: (context, provider, _) {
        switch (provider.state) {
          case LoadingState.loading:
            return const Center(child: CircularProgressIndicator());
          case LoadingState.loaded:
            return SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    Expanded(
                      flex: 1,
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
                                      profilePicture == null
                                          ? Icons.add
                                          : Icons.edit,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ),
                              Visibility(
                                visible:
                                    profilePicture != profile?.profilePicture,
                                child: GestureDetector(
                                  onTap: refreshProfilePicture,
                                  child: Align(
                                    alignment: Alignment.bottomLeft,
                                    child: CircleAvatar(
                                      radius: 18,
                                      backgroundColor: Colors.white,
                                      child: Icon(
                                        Icons.refresh,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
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
                      flex: 5,
                      child: Form(
                        key: formKey,
                        child: ListView(
                          scrollDirection: Axis.vertical,
                          shrinkWrap: true,
                          key: const PageStorageKey<String>("customerForm"),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          children: [
                            // Nudge to verify email and earn +1 use
                            if (!provider.emailVerified) ...[
                              Card(
                                margin:
                                    const EdgeInsets.only(top: 10, bottom: 8),
                                color: colorScheme.primaryContainer,
                                child: ListTile(
                                  leading: Icon(
                                    Icons.mark_email_unread_outlined,
                                    color: colorScheme.onPrimary,
                                  ),
                                  title: Text(
                                    localization.emailVerificationNudgeTitle,
                                    style: textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    localization.emailVerificationNudgeBody,
                                    style: textTheme.bodySmall,
                                  ),
                                  trailing: const Icon(Icons.arrow_forward_ios,
                                      size: 14),
                                  onTap: () => Navigator.of(context).push(
                                    SlideRightRoute(
                                        page: const EmailVerificationPage()),
                                  ),
                                ),
                              ),
                            ],
                            Container(
                              margin: const EdgeInsets.only(top: 10),
                              child: DefaultTextFormField(
                                controller: _nameController,
                                label: localization.name,
                              ),
                            ),
                            const SizedBox(height: 20),
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                SlideRightRoute(page: UpdateEmailPage()),
                              ),
                              child: DefaultTextFormField(
                                controller: _emailController,
                                label: localization.email,
                                enabled: false,
                                trailing: Icon(Icons.arrow_forward_ios),
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: saveProfile,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colorScheme.surface,
                                padding:
                                    const EdgeInsets.fromLTRB(20, 10, 20, 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10.0),
                                  side: BorderSide(
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                              label: Text(
                                localization.save,
                                style: TextStyle(color: Colors.green),
                              ),
                              icon: Icon(Iconsax.verify, color: Colors.green),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).push(
                          SlideRightRoute(page: ConfirmDeleteUserPage()),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.error,
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: Text(
                          localization.deleteAccount,
                          style: textTheme.titleSmall!.copyWith(
                            color: colorScheme.onError,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          case LoadingState.error:
            return Center(child: Text(localization.errorLoadingProfile));

          case LoadingState.initial:
            return const SizedBox.shrink();
        }
      }),
    );
  }
}
