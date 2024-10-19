import 'package:flutter/material.dart';
import 'package:symface/pages/signup.dart';
import 'package:symface/resources/auth_methods.dart';
import 'package:symface/widgets/text_input_field.dart';
import 'package:symface/widgets/utils.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    loginUser() async {
      String? response = await AuthMethods().loginUser(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (response != null && context.mounted) {
        return showDialog<void>(
          context: context,
          barrierDismissible: false, // user must tap button!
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
    }

    return Scaffold(
      appBar: getDefaultAppBar(
        ctx: context,
        title: "Login",
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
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
                  controller: _emailController,
                  label: "Senha",
                  required: true,
                  isPassword: true,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: loginUser,
                child: const Text("Entrar"),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: const Text(
                      "Não tem uma conta?",
                      //style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 5),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => const SignupPage(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: const Text(
                        "Registre-se",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
