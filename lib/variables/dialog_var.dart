import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ActionItem {
  String key;
  String name;
  IconData? icon;

  ActionItem({required this.key, required this.name, required this.icon});
}

class DialogVar extends GetxController {
  Future<String?> showActionSheet({
    required BuildContext context,
    required List<ActionItem> list,
  }) async {
    return showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        top: false,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final item in list)
              ListTile(
                leading: item.icon == null ? null : Icon(item.icon),
                title: Text(item.name),
                onTap: () => Navigator.pop(context, item.key),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> showOkDialog({
    required BuildContext context,
    required String title,
    required String content,
    String? okText,
    VoidCallback? okHandler,
  }) async {
    await showOkDialogRaw(
      context: context,
      title: title,
      child: Text(content),
      okText: okText,
      okHandler: okHandler,
    );
  }

  Future<void> showOkDialogRaw({
    required BuildContext context,
    required String title,
    required Widget child,
    String? okText,
    VoidCallback? okHandler,
  }) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: SizedBox(width: 320, child: child),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              okHandler?.call();
            },
            child: Text(okText ?? 'ok'.tr),
          ),
        ],
      ),
    );
  }

  Future<void> showOkCancelDialogRaw({
    required BuildContext context,
    required String title,
    required Widget child,
    String? okText,
    String? cancelText,
    required Future<void> Function() okHandler,
    VoidCallback? cancelHandler,
  }) async {
    var busy = false;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => PopScope(
          canPop: !busy,
          child: AlertDialog(
            scrollable: true,
            title: Text(title),
            content: SizedBox(width: 320, child: child),
            actions: [
              OutlinedButton(
                onPressed: busy
                    ? null
                    : () {
                        cancelHandler?.call();
                        Navigator.pop(context);
                      },
                child: Text(cancelText ?? 'cancel'.tr),
              ),
              FilledButton(
                onPressed: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        try {
                          await okHandler();
                        } finally {
                          if (context.mounted) Navigator.pop(context);
                        }
                      },
                child: Text(okText ?? 'continue'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> showOkCancelDialog({
    required BuildContext context,
    required String title,
    required String content,
    String? okText,
    String? cancelText,
    bool horizontal = true,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            final buttons = [
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(cancelText ?? 'cancel'.tr),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(okText ?? 'continue'.tr),
              ),
            ];
            return AlertDialog(
              scrollable: true,
              title: Text(title),
              content: Text(content),
              actions: horizontal
                  ? buttons
                  : [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: buttons,
                      ),
                    ],
            );
          },
        ) ??
        false;
  }

  Future<bool> showLyricDialog(BuildContext context) async {
    return await showOkCancelDialog(
      horizontal: false,
      context: context,
      title: "enableLyric".tr,
      content: "lyricLicense".tr,
      okText: "agreeAndEnable".tr,
      cancelText: "keepDisabled".tr,
    );
  }
}
