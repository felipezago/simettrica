import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:symface/widgets/utils.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DefaultTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final bool isPassword;
  final String? Function(String?)? validator;
  final bool enabled;
  final List<TextInputFormatter>? formatters;

  const DefaultTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.formatters,
    this.required = false,
    this.isPassword = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    String? requiredValidator(String? value) {
      AppLocalizations? localization = AppLocalizations.of(context);

      if (value == null || value.isEmpty) {
        return localization!.requiredField;
      }
      return null;
    }

    String? Function(String?)? selectedValidator;
    if (validator != null) {
      selectedValidator = validator;
    } else if (required) {
      selectedValidator = requiredValidator;
    }

    return TextFormField(
      decoration: getFormFieldInputDecorationDefault(
        context: context,
        label: label,
      ),
      controller: controller,
      textInputAction: TextInputAction.done,
      validator: selectedValidator,
      obscureText: isPassword,
      enabled: enabled,
      inputFormatters: formatters,
    );
  }
}
