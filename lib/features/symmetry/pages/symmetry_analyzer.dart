import 'package:flutter/material.dart';
import 'package:simettrica/data/model/customer.dart';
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
  }

  @override
  void dispose() {
    disposeState();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, customer, chooseCustomer),
      body: buildBody(context),
    );
  }
}
