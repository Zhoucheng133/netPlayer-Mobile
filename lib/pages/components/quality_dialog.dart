import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/variables/dialog_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> showQualityDialog(BuildContext context) async {
  final SettingsVar s = Get.find();
  final DialogVar d = Get.find();

  final List<String> types = ['cellularAndWiFi'.tr, 'cellularOnly'.tr];

  final List<String> qualitiesAll = ['original'.tr, '128Kbps', '320Kbps'];

  CustomQuality local = s.quality.value;

  bool cellularOnly = local.cellularOnly == true;
  int quality = local.quality;

  await d.showOkCancelDialogRaw(
    title: 'changeQuality'.tr,
    context: context,
    okText: 'ok'.tr,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<int>(
          borderRadius: BorderRadius.circular(10),
          isExpanded: true,
          initialValue: cellularOnly ? 1 : 0,
          items: List.generate(
            types.length,
            (i) => DropdownMenuItem(value: i, child: Text(types[i])),
          ),
          onChanged: (value) => cellularOnly = value == 1,
        ),
        const SizedBox(height: 15),
        DropdownButtonFormField<int>(
          borderRadius: BorderRadius.circular(10),
          isExpanded: true,
          initialValue: quality,
          items: List.generate(
            qualitiesAll.length,
            (i) => DropdownMenuItem(
              value: const [0, 128, 320][i],
              child: Text(qualitiesAll[i]),
            ),
          ),
          onChanged: (value) {
            if (value != null) quality = value;
          },
        ),
      ],
    ),
    okHandler: () async {
      s.quality.value.cellularOnly = cellularOnly;
      s.quality.value.quality = quality;
      s.quality.refresh();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('quality', jsonEncode(s.quality.value.toJson()));
    },
  );
}
