import 'dart:math';

import 'package:simettrica/data/services/remote_config_service.dart';

class UsageRampService {
  int daysSinceInstall(DateTime installDate, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final start = DateTime(
      installDate.year,
      installDate.month,
      installDate.day,
    );
    final end = DateTime(current.year, current.month, current.day);
    final diff = end.difference(start);
    return max(0, diff.inDays);
  }

  int effectiveMaxUsageLimit({
    required int maxUsageLimit,
    required int daysSinceInstall,
  }) {
    if (!RemoteConfigService.usageRampEnabled) return maxUsageLimit;

    final schedule = RemoteConfigService.usageRampSchedule;
    final rampLimit =
        schedule[daysSinceInstall] ?? RemoteConfigService.usageRampDefaultLimit;

    return max(maxUsageLimit, rampLimit);
  }
}
