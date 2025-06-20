import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:simettrica/core/enums/line_direction.dart';
import 'package:simettrica/data/model/symmetry_settings.dart';

class SymmetrySettingsModal extends StatefulWidget {
  final Function(SymmetrySettings settings) onApply;
  final SymmetrySettings settings;

  const SymmetrySettingsModal({
    super.key,
    required this.onApply,
    required this.settings,
  });

  @override
  State<SymmetrySettingsModal> createState() => _SymmetrySettingsModalState();
}

class _SymmetrySettingsModalState extends State<SymmetrySettingsModal> {
  late SymmetrySettings settings;

  bool settingsSaved = false;

  @override
  void initState() {
    super.initState();

    settings = widget.settings;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localization = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      onPopInvokedWithResult: (didPop, res) {
        if (didPop && !settingsSaved) {
          widget.onApply(settings);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: colorScheme.onSurface.withAlpha(102),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Icon(
                            FontAwesomeIcons.sliders,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            localization!.settings,
                            style: textTheme.headlineSmall?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        height: 1,
                        color: colorScheme.onSurface.withAlpha(76),
                      ),
                    ],
                  ),
                ),

                // CONTEÚDO SCROLLÁVEL
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(
                          context,
                          localization.lineOrientation,
                          FontAwesomeIcons.compass,
                        ),
                        const SizedBox(height: 8),

                        Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withAlpha(76),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildToggleOption(
                                  context,
                                  localization.vertical,
                                  FontAwesomeIcons.gripLinesVertical,
                                  settings.lineDirection ==
                                      LineDirection.vertical,
                                  () => setState(
                                    () {
                                      settings = settings.copyWith(
                                        lineDirection: LineDirection.vertical,
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Expanded(
                                child: _buildToggleOption(
                                  context,
                                  localization.horizontal,
                                  FontAwesomeIcons.gripLines,
                                  settings.lineDirection ==
                                      LineDirection.horizontal,
                                  () => setState(
                                    () {
                                      settings = settings.copyWith(
                                        lineDirection: LineDirection.horizontal,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Seção: Visibilidade
                        _buildSectionTitle(
                          context,
                          localization.visibility,
                          FontAwesomeIcons.eye,
                        ),

                        Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withAlpha(76),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: SwitchListTile(
                            title: Text(
                              localization.showLines,
                              style: textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              settings.showLines
                                  ? localization.visibleLines
                                  : localization.hiddenLines,
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface,
                              ),
                            ),
                            value: settings.showLines,
                            onChanged: (value) {
                              setState(
                                () => settings =
                                    settings.copyWith(showLines: value),
                              );
                            },
                            contentPadding: EdgeInsets.zero,
                            activeColor: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Seção: Espessura das Linhas
                        _buildSectionTitle(
                          context,
                          localization.lineThickness,
                          FontAwesomeIcons.paintbrush,
                        ),
                        const SizedBox(height: 8),

                        Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withAlpha(76),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    localization.thickness,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primary.withAlpha(25),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${settings.lineThickness.toStringAsFixed(1)}px',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: colorScheme.primary,
                                  inactiveTrackColor:
                                      colorScheme.secondary.withAlpha(76),
                                  thumbColor: colorScheme.primary,
                                  overlayColor:
                                      colorScheme.primary.withAlpha(25),
                                  valueIndicatorColor: colorScheme.primary,
                                  trackHeight: 4,
                                ),
                                child: Slider(
                                  value: settings.lineThickness,
                                  min: 1.0,
                                  max: 5.0,
                                  divisions: 8,
                                  onChanged: (value) {
                                    setState(
                                      () => settings = settings.copyWith(
                                          lineThickness: value),
                                    );
                                  },
                                ),
                              ),
                              // Indicadores visuais
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildThicknessIndicator(
                                    context,
                                    localization.thin,
                                    1.0,
                                  ),
                                  _buildThicknessIndicator(
                                    context,
                                    localization.average,
                                    3.0,
                                  ),
                                  _buildThicknessIndicator(
                                    context,
                                    localization.thick,
                                    5.0,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Botão de Salvar
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () {
                              settingsSaved = true;
                              widget.onApply(settings);
                              Navigator.pop(context);
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(FontAwesomeIcons.check, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  localization.applySettings,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: colorScheme.onPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Icon(
          icon,
          color: colorScheme.onSurface,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: textTheme.titleSmall?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildToggleOption(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: textTheme.bodyMedium?.copyWith(
                color:
                    isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThicknessIndicator(
      BuildContext context, String label, double value) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSelected = (settings.lineThickness - value).abs() < 0.5;

    return Column(
      children: [
        Container(
          width: 20,
          height: value,
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.onSurface.withAlpha(127),
            borderRadius: BorderRadius.circular(value / 2),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
