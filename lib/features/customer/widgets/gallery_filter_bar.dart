import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class GalleryFilterBar extends StatefulWidget {
  final Function(String? year, String? month) onFilter;
  final List<String> availableYears;

  const GalleryFilterBar({
    required this.onFilter,
    required this.availableYears,
    super.key,
  });

  @override
  State<GalleryFilterBar> createState() => _GalleryFilterBarState();
}

class _GalleryFilterBarState extends State<GalleryFilterBar> {
  String? selectedYear;
  String? selectedMonth;

  static const List<String> months = [
    "Janeiro",
    "Fevereiro",
    "Março",
    "Abril",
    "Maio",
    "Junho",
    "Julho",
    "Agosto",
    "Setembro",
    "Outubro",
    "Novembro",
    "Dezembro",
  ];

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        SizedBox(
          width: 150,
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              prefixIcon:
                  Icon(Icons.calendar_today, color: colorScheme.primary),
              labelText: localization.year,
              labelStyle:
                  textTheme.bodyMedium?.copyWith(color: colorScheme.primary),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
            ),
            isExpanded: true,
            value: selectedYear,
            onChanged: (value) {
              setState(() => selectedYear = value);
              widget.onFilter(value, selectedMonth);
            },
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(
                  localization.all,
                  style: textTheme.bodyMedium
                      ?.copyWith(color: colorScheme.onSurface),
                ),
              ),
              ...widget.availableYears.map((y) => DropdownMenuItem(
                    value: y,
                    child: Text(
                      y,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.onSurface),
                    ),
                  ))
            ],
          ),
        ),
        SizedBox(
          width: 150,
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.date_range, color: colorScheme.primary),
              labelText: localization.month,
              labelStyle:
                  textTheme.bodyMedium?.copyWith(color: colorScheme.primary),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: colorScheme.primary),
              ),
            ),
            isExpanded: true,
            value: selectedMonth,
            onChanged: (value) {
              setState(() => selectedMonth = value);
              widget.onFilter(selectedYear, value);
            },
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(
                  localization.all,
                  style: textTheme.bodyMedium
                      ?.copyWith(color: colorScheme.onSurface),
                ),
              ),
              ...List.generate(
                12,
                (i) => DropdownMenuItem(
                  value: (i + 1).toString().padLeft(2, '0'),
                  child: Text(
                    months[i],
                    style: textTheme.bodyMedium
                        ?.copyWith(color: colorScheme.onSurface),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    );
  }
}
