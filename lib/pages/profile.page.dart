import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:symface/model/user.dart';
import 'package:symface/provider/user_provider.dart';
import 'package:symface/widgets/text_input_field.dart';
import 'package:symface/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  UserProfile? profile;

  bool editMode = false;

  late final UserProvider userProvider;

  @override
  void initState() {
    super.initState();

    userProvider = Provider.of<UserProvider>(context, listen: false);
    userProvider.refreshUser();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void saveProfile() async {
    if (!mounted || profile == null) return;
    if (formKey.currentState == null) return;
    if (!formKey.currentState!.validate()) return;

    /*final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final NavigatorState navigator = Navigator.of(context);

    UserProfile profileToSave = profile!.copyWith(
      name: _nameController.text,
      email: _emailController.text,
    );

    String? error = "Erro ao atualizar dados";
    if (error != null) {
      messenger.showSnackBar(getErrorSnackBar(error));
      return;
    }

    messenger
        .showSnackBar(getSuccessSnackBar("Perfil atualizado com sucesso!"));
    navigator.pop({'needsUpdate': true});*/
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? localization = AppLocalizations.of(context);

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: localization!.profile,
        actions: [
          Visibility(
            visible: editMode,
            child: GestureDetector(
              onTap: saveProfile,
              child: const Icon(
                Icons.save,
                color: Colors.green,
              ),
            ),
          ),
          Visibility(
            visible: !editMode,
            child: GestureDetector(
              onTap: () {
                setState(() => editMode = !editMode);
              },
              child: const Icon(Icons.edit),
            ),
          ),
        ],
      ),
      body: Consumer<UserProvider>(builder: (context, provider, _) {
        switch (provider.state) {
          case LoadingState.loading:
            return const Center(child: CircularProgressIndicator());
          case LoadingState.loaded:
            _nameController.text = provider.user!.name;
            _emailController.text = provider.user!.email;

            return SafeArea(
                child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Form(
                    key: formKey,
                    child: ListView(
                      scrollDirection: Axis.vertical,
                      shrinkWrap: true,
                      key: const PageStorageKey<String>("customerForm"),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          child: DefaultTextFormField(
                            controller: _nameController,
                            label: "Nome",
                            enabled: editMode,
                          ),
                        ),
                        const SizedBox(height: 15),
                        DefaultTextFormField(
                          controller: _emailController,
                          label: "Email",
                          enabled: editMode,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: const Text(
                            "Deletar Conta",
                            style: TextStyle(color: Colors.redAccent),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ));
          case LoadingState.error:
            return const Center(
              child:
                  Text("Erro ao carregar perfil. Tente novamente mais tarde."),
            );

          case LoadingState.initial:
          default:
            return const SizedBox.shrink();
        }
      }),
    );
  }
}
