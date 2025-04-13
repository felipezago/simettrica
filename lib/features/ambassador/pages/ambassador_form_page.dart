import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:simettrica/core/components/default_app_bar.dart';
import 'package:simettrica/core/enums/loading_state.dart';
import 'package:simettrica/core/enums/permission.dart';
import 'package:simettrica/data/model/ambassador.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';
import 'package:simettrica/core/components/text_input_field.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:simettrica/features/user/providers/user.provider.dart';

class AmbassadorFormPage extends StatefulWidget {
  final Ambassador? ambassador;

  const AmbassadorFormPage({super.key, this.ambassador});

  @override
  State<AmbassadorFormPage> createState() => _AmbassadorFormPageState();
}

class _AmbassadorFormPageState extends State<AmbassadorFormPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  BranchContentMetaData metadata = BranchContentMetaData();
  BranchLinkProperties lp = BranchLinkProperties();
  late BranchUniversalObject buo;

  bool get isCreate => widget.ambassador == null;

  @override
  void initState() {
    super.initState();

    if (!isCreate) {
      _emailController.text = widget.ambassador!.email;
      _codeController.text = widget.ambassador!.linkUrl ?? "";

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final AmbassadorProvider ambassadorProvider =
            context.read<AmbassadorProvider>();

        ambassadorProvider.lookForAccount(_emailController.text);

        if (widget.ambassador!.code != null) {
          ambassadorProvider
              .countUsersWithIndicationCode(widget.ambassador!.code!);
        }
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void createOrUpdateAmbassador(AmbassadorProvider ambassadorProvider) async {
    if (!mounted) return;
    if (formKey.currentState == null) return;
    if (!formKey.currentState!.validate()) return;

    final AppLocalizations? t = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);
    final loaderOverlay = context.loaderOverlay;

    Ambassador ambassador;
    if (isCreate) {
      ambassador = Ambassador(email: _emailController.text);
    } else {
      ambassador = widget.ambassador!.copyWith(email: _emailController.text);
    }

    loaderOverlay.show();
    String? error = await ambassadorProvider.createOrUpdate(ambassador);
    loaderOverlay.hide();

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    messenger.showSnackBar(
      getSuccessSnackBar(
          isCreate ? t!.ambassadorCreated : t!.ambassadorUpdated),
    );
    navigator.pop({'needsUpdate': true});
  }

  void _deleteAmbassador(AmbassadorProvider ambassadorProvider) async {
    if (!mounted) return null;

    final AppLocalizations? localization = AppLocalizations.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    String? error;

    if (widget.ambassador?.uid != null) {
      await ambassadorProvider.delete(widget.ambassador!.uid!);
    } else {
      error = localization!.invalidAmbassador;
    }

    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return null;
    }

    messenger.showSnackBar(getSuccessSnackBar(localization!.ambassadorRemoved));
    navigator.pop({'needsUpdate': true});
  }

  bool isEmailValid(String email) {
    return RegExp(
            r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
  }

  void deleteAmbassador(AmbassadorProvider ambassadorProvider) async {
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
          localization.confirmRemoveAmbassador,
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
            onPressed: () => _deleteAmbassador(ambassadorProvider),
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final AmbassadorProvider ambassadorProvider =
        Provider.of<AmbassadorProvider>(context, listen: false);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool userIsAmbassador =
        context.read<UserProvider>().user?.permission == Permission.ambassador;

    return Scaffold(
      appBar: DefaultAppBar(
        title:
            "${isCreate ? localization!.newStr("") : ""} ${localization!.ambassor}",
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              if (widget.ambassador?.linkUrl != null)
                const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        Visibility(
                          visible:
                              !isCreate && widget.ambassador?.linkUrl != null,
                          child: Row(
                            children: [
                              Expanded(
                                flex: 11,
                                child: DefaultTextFormField(
                                  controller: _codeController,
                                  label: "Link",
                                  enabled: false,
                                  decoration: InputDecoration(
                                    labelText: "Link",
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                flex: 1,
                                child: IconButton(
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: _codeController.text),
                                    );
                                  },
                                  icon: Icon(
                                    Icons.copy,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 15),
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _emailController,
                            label: localization.email,
                            enabled: isCreate,
                            validator: (input) =>
                                input == null || isEmailValid(input)
                                    ? null
                                    : localization.invalidEmail,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!isCreate)
                          Consumer<AmbassadorProvider>(
                            builder: (context, ambassadorProvider, child) {
                              if (ambassadorProvider.state ==
                                  LoadingState.loading) {
                                return Center(
                                    child: CircularProgressIndicator());
                              }

                              return Column(
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 10),
                                    child: Visibility(
                                      visible:
                                          !userIsAmbassador,
                                      child: Row(
                                        children: [
                                          Icon(
                                            ambassadorProvider.hasAcccount
                                                ? Icons.check
                                                : Icons.error,
                                            color:
                                                ambassadorProvider.hasAcccount
                                                    ? Colors.lightGreen
                                                    : Colors.redAccent,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            ambassadorProvider.hasAcccount
                                                ? localization
                                                    .ambassadorHasAccount
                                                : localization
                                                    .ambassadorDoesntHaveAccount,
                                            style: TextStyle(
                                              color: colorScheme.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Visibility(
                                    visible:
                                        ambassadorProvider.referredUsers > 0,
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check,
                                          color: Colors.lightGreen,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          localization.referredUsers(
                                              ambassadorProvider.referredUsers),
                                          style: TextStyle(
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Visibility(
                              visible: !isCreate && !userIsAmbassador,
                              child: Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () =>
                                      deleteAmbassador(ambassadorProvider),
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
                            Visibility(
                              visible: isCreate,
                              child: Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => createOrUpdateAmbassador(
                                      ambassadorProvider),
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
                                    localization.save,
                                    style: TextStyle(color: Colors.green),
                                  ),
                                  icon: Icon(
                                    Iconsax.verify,
                                    color: Colors.green,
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
            ],
          ),
        ),
      ),
    );
  }
}
