import 'package:flutter/material.dart';
import 'package:simettrica/core/tools/misc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DefaultTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final bool isPassword;
  final String? Function(String?)? validator;
  final bool enabled;
  final Widget? trailing;
  final TextInputAction inputAction;
  final int maxLines;
  final Color? labelColor;
  final Color? focusedBorderColor;
  final Color? enabledBorderColor;
  final InputDecoration? decoration;

  const DefaultTextFormField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.trailing,
    this.decoration,
    this.labelColor,
    this.focusedBorderColor,
    this.enabledBorderColor,
    this.required = false,
    this.isPassword = false,
    this.enabled = true,
    this.inputAction = TextInputAction.next,
    this.maxLines = 1,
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
      decoration: decoration ??
          getFormFieldInputDecorationDefault(
            context: context,
            label: label,
            labelColor: labelColor,
            focusedBorderColor: focusedBorderColor,
            enabledBorderColor: enabledBorderColor,
            trailing: trailing,
          ),
      controller: controller,
      textInputAction: inputAction,
      validator: selectedValidator,
      obscureText: isPassword,
      enabled: enabled,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: labelColor ?? Theme.of(context).colorScheme.onSurface,
          ),
    );
  }
}
