import 'dart:math';

import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class Utils {
  static String generateCode(int lenght) {
    const chars =
        'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';

    return String.fromCharCodes(
      Iterable.generate(
        lenght,
        (_) => chars.codeUnitAt(
          Random().nextInt(chars.length),
        ),
      ),
    );
  }

  static generateShortUrl(String code) async {
    String dateString =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final BranchContentMetaData metadata = BranchContentMetaData()
      ..addCustomMetadata('indication_code', code);

    final canonicalIdentifier = const Uuid().v4();
    final BranchUniversalObject buo = BranchUniversalObject(
      canonicalIdentifier: 'flutter/branch_$canonicalIdentifier',
      title: 'Flutter Branch Plugin - $dateString',
      contentDescription: 'Flutter Branch Description - $dateString',
      contentMetadata: metadata,
      keywords: ['Plugin', 'Branch', 'Flutter'],
      publiclyIndex: true,
      locallyIndex: true,
    );
    final BranchLinkProperties lp = BranchLinkProperties(
        channel: 'share',
        feature: 'sharing',
        stage: 'new share',
        campaign: 'campaign',
        tags: ['one', 'two', 'three'])
      ..addControlParam('\$uri_redirect_mode', '1')
      ..addControlParam('\$ios_nativelink', true)
      ..addControlParam('\$match_duration', 7200);

    final BranchResponse response =
        await FlutterBranchSdk.getShortUrl(buo: buo, linkProperties: lp);
    return response.success ? response.result : null;
  }
}
