import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:simettrica/data/model/customer.dart';
import 'package:simettrica/data/services/analytics_service.dart';
import 'symmetry_analyzer_utils.dart';
import 'symmetry_analyzer_ui.dart';

class SymmetryAnalyzer extends StatefulWidget {
  final Customer? customer;

  const SymmetryAnalyzer({super.key, this.customer});

  @override
  State<SymmetryAnalyzer> createState() => _SymmetryAnalyzerState();
}

class _SymmetryAnalyzerState extends SymmetryAnalyzerBase<SymmetryAnalyzer>
    with SymmetryAnalyzerUI {
  @override
  void initState() {
    super.initState();
    initializeState(widget.customer);
    AnalyticsService.logScreenView(screenName: 'symmetry_analyzer');
  }

  @override
  void dispose() {
    disposeState();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: colorScheme.surface,
        statusBarIconBrightness: colorScheme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: colorScheme.brightness,
      ),
    );

    return Scaffold(
      appBar: buildAppBar(context, customer, chooseCustomer),
      body: buildBody(context),
    );
  }
}
