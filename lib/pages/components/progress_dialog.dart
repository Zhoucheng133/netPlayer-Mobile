import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/variables/dialog_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> showProgressDialog(BuildContext context) async {
  SettingsVar s = Get.find();
  DialogVar d = Get.find();
  final List<String> types = ['close'.tr, 'ring'.tr, 'background'.tr];

  var style = s.progressStyle.value.index;

  await d.showOkCancelDialogRaw(
    context: context,
    title: 'progressbarStyle'.tr,
    child: DropdownButtonFormField<int>(
      borderRadius: BorderRadius.circular(10),
      isExpanded: true,
      initialValue: style,
      items: List.generate(
        types.length,
        (i) => DropdownMenuItem(value: i, child: Text(types[i])),
      ),
      onChanged: (value) {
        if (value != null) style = value;
      },
    ),
    cancelText: "cancel".tr,
    okText: 'ok'.tr,
    okHandler: () async {
      s.progressStyle.value = ProgressStyle.values[style];
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt('progressStyle', style);
    },
  );
}
