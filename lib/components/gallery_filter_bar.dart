import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class GalleryFilterBar extends StatefulWidget {
  final Function(String? selectedYear, String? selectedMonth) onFilter;
  final List<String> availableYears;

  const GalleryFilterBar(
      {super.key, required this.onFilter, this.availableYears = const []});

  @override
  State<GalleryFilterBar> createState() => _GalleryFilterBarState();
}

class _GalleryFilterBarState extends State<GalleryFilterBar> {
  String? selectedYear;
  String? selectedMonth;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: InputDecorator(
            decoration: InputDecoration(
              labelStyle: textTheme.bodyLarge!.copyWith(
                color: colorScheme.onSurface,
              ),
              labelText: localization!.year,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                style: textTheme.titleSmall!.copyWith(
                  color: colorScheme.onSurface,
                ),
                value: selectedYear,
                onChanged: (String? newYear) {
                  setState(() => selectedYear = newYear);
                  widget.onFilter(selectedYear, selectedMonth);
                },
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(
                      localization.all,
                      style: textTheme.titleSmall!.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  ...widget.availableYears
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: textTheme.titleSmall!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 16),
        Flexible(
          child: InputDecorator(
            decoration: InputDecoration(
              labelStyle: textTheme.bodyLarge!.copyWith(
                color: colorScheme.onSurface,
              ),
              labelText: localization.month,
              border: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                style: textTheme.titleSmall!.copyWith(
                  color: colorScheme.onSurface,
                ),
                value: selectedMonth,
                onChanged: (String? newMonth) {
                  setState(() {
                    selectedMonth = newMonth;
                  });
                  widget.onFilter(selectedYear, selectedMonth);
                },
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(
                      localization.all,
                      style: textTheme.titleSmall!.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  ...List<String>.generate(
                    12,
                    (int index) => (index + 1).toString().padLeft(2, '0'),
                  ).map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: textTheme.titleSmall!.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
