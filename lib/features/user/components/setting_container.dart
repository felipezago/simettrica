import 'package:flutter/material.dart';
import 'package:simettrica/features/user/components/setting_item.dart';
import 'package:simettrica/features/user/components/setting_title.dart';

class SettingContainer extends StatelessWidget {
  final String title;
  final IconData iconData;
  final double iconSize;
  final EdgeInsets? margin;
  final List<SettingItem> settingItems;

  const SettingContainer({
    super.key,
    this.margin,
    this.iconSize = 24,
    required this.title,
    required this.settingItems,
    required this.iconData,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: Column(
        children: [
          SettingTitle(
            name: title,
            iconData: iconData,
            iconSize: iconSize,
          ),
          const SizedBox(height: 10),
          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: settingItems,
          ),
        ],
      ),
    );
  }
}
