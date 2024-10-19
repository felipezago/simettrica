import 'package:flutter/material.dart';
import 'package:symface/widgets/utils.dart';

class TextInputField extends StatelessWidget {
  final String hint;
  final bool password;
  final TextInputType inputType;
  final TextEditingController controller;

  const TextInputField({
    super.key,
    required this.hint,
    required this.controller,
    this.inputType = TextInputType.text,
    this.password = false,
  });

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderSide: Divider.createBorderSide(context),
    );

    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        border: inputBorder,
        enabledBorder: inputBorder,
        filled: true,
        contentPadding: const EdgeInsets.all(8),
      ),
      keyboardType: inputType,
      obscureText: password,
    );
  }
}

class DefaultTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final bool isPassword;

  const DefaultTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.required = false,
    this.isPassword = false,
  });

  String? requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Campo Obrigatório!";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      decoration: getFormFieldInputDecorationDefault(
        context: context,
        label: label,
      ),
      controller: controller,
      textInputAction: TextInputAction.done,
      validator: required ? requiredValidator : null,
      obscureText: isPassword,
    );
  }
}
