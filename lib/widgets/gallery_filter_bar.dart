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

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: localization!.year,
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: selectedYear,
                onChanged: (String? newYear) {
                  setState(() => selectedYear = newYear);
                  widget.onFilter(selectedYear, selectedMonth);
                },
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(localization.all),
                  ),
                  ...widget.availableYears
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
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
              labelText: localization.month,
              border: OutlineInputBorder(),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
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
                    child: Text(localization.all),
                  ),
                  ...List<String>.generate(
                    12,
                    (int index) => (index + 1).toString().padLeft(2, '0'),
                  ).map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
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
