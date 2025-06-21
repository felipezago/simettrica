import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:simettrica/features/ambassador/providers/ambassador.provider.dart';

Future<Offering?> getOffering({
  required BuildContext context,
  required String? indicationCode,
}) async {
  final offerings = await Purchases.getOfferings();
  Offering? offering;

  if (indicationCode != null && context.mounted) {
    final ambassadorProvider = context.read<AmbassadorProvider>();

    await ambassadorProvider.countUsersWithIndicationCode(indicationCode);

    if (ambassadorProvider.referredUsers >= 50) {
      offering = offerings.getOffering("20_off");
    } else {
      offering = offerings.getOffering("10_off");
    }
  }

  return offering;
}
