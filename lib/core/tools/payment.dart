import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/data/services/indication_code_store.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';

Future<Offering?> getOffering({
  required BuildContext context,
  required String? indicationCode,
}) async {
  // For guests the Firestore user doc has no indicationCode; fall back to the
  // locally stored attributed or pending code captured from the Branch link.
  String? resolvedCode = indicationCode;
  if (resolvedCode == null) {
    resolvedCode = await IndicationCodeStore().getAttributed();
    resolvedCode ??= await IndicationCodeStore().getPending();
  }

  final offerings = await Purchases.getOfferings();
  Offering? offering;

  if (resolvedCode != null && context.mounted) {
    final ambassadorProvider = context.read<AmbassadorProvider>();

    await ambassadorProvider.countUsersWithIndicationCode(resolvedCode);

    if (ambassadorProvider.referredUsers >= 50) {
      offering = offerings.getOffering("20_off");
    } else {
      offering = offerings.getOffering("10_off");
    }
  }

  return offering;
}
