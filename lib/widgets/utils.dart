import 'package:flutter/material.dart';

AppBar getDefaultAppBar({
  required BuildContext ctx,
  required String title,
  List<Widget>? actions,
  bool automaticallyImplyLeading = true,
}) {
  return AppBar(
    title: Text(title),
    centerTitle: true,
    elevation: 0,
    actions: actions,
    automaticallyImplyLeading: automaticallyImplyLeading,
  );
}

InputDecoration getFormFieldInputDecorationDefault({
  required BuildContext context,
  String label = "",
  String placeholder = "",
  Widget? trailing,
}) {
  return InputDecoration(
    labelText: label,
    hintText: placeholder,
    contentPadding: const EdgeInsets.only(left: 10),
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.secondary,
      ),
    ),
    errorBorder: UnderlineInputBorder(
      borderSide: BorderSide(
        color: Theme.of(context).colorScheme.error,
      ),
    ),
    errorStyle: TextStyle(
      color: Theme.of(context).colorScheme.error,
    ),
    labelStyle: const TextStyle(
      color: Colors.white,
      fontSize: 14,
    ),
    suffixIcon: trailing,
  );
}
