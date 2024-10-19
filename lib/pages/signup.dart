import 'package:flutter/material.dart';
import 'package:symface/pages/login.dart';
import 'package:symface/resources/auth_methods.dart';
import 'package:symface/widgets/text_input_field.dart';
import 'package:symface/widgets/utils.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void registerUser() async {
    if (formKey.currentState == null) return null;
    if (!formKey.currentState!.validate()) return null;

    String? response = await AuthMethods().registerUser(
      email: _emailController.text,
      name: _nameController.text,
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (response != null) {
      return showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Erro'),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  Text(response),
                ],
              ),
            ),
            actions: <Widget>[
              TextButton(
                child: const Text('Ok'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (ctx) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: "Cadastro",
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Form(
                key: formKey,
                child: ListView(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  key: const PageStorageKey<String>("signUpForm"),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _nameController,
                        label: "Nome",
                        required: true,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _emailController,
                        label: "Email",
                        required: true,
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 10),
                      child: DefaultTextFormField(
                        controller: _passwordController,
                        label: "Senha",
                        required: true,
                        isPassword: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: registerUser,
                child: const Text("Registrar"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
