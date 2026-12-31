import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/variables/download_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';

class DownloadTaskTile extends StatelessWidget {
  final DownloadTask task;

  const DownloadTaskTile({super.key, required this.task});

  String _size(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final downloads = Get.find<DownloadVar>();
    final settings = Get.find<SettingsVar>();
    final colors = Theme.of(context).colorScheme;
    return Obx(() {
      final status = task.status.value;
      final progress = task.progress.value;
      final fraction = progress.fraction;
      final running = status == DownloadStatus.downloading;
      final failed = status == DownloadStatus.failed;
      final (action, icon) = switch (status) {
        DownloadStatus.downloading ||
        DownloadStatus.queued => ('pauseDownload', Icons.pause_rounded),
        DownloadStatus.paused => ('continue', Icons.play_arrow_rounded),
        DownloadStatus.failed => ('retryDownload', Icons.refresh_rounded),
      };
      final label = switch (status) {
        DownloadStatus.downloading => '${_size(progress.bytesPerSecond)}/s',
        DownloadStatus.queued => 'downloadQueued'.tr,
        DownloadStatus.paused => 'downloadPaused'.tr,
        DownloadStatus.failed => 'downloadFailed'.tr,
      };
      final detail = fraction == null
          ? _size(progress.received)
          : '${(fraction * 100).floor()}%  ·  ${_size(progress.received)} / ${_size(progress.total)}';
      final color = failed ? colors.error : settings.themeAccentColor;
      return Material(
        color: settings.darkMode.value ? settings.bgColor2 : Colors.white,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (task.artist.isNotEmpty)
                      Text(
                        task.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: fraction ?? (running ? null : 0),
                      color: color,
                      backgroundColor: colors.onSurface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          Text(
                            detail,
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            label,
                            style: TextStyle(fontSize: 12, color: color),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: action.tr,
                onPressed: () => task.canPause
                    ? downloads.pause(task)
                    : downloads.resume(task),
                icon: Icon(icon),
              ),
              IconButton(
                tooltip: 'cancel'.tr,
                onPressed: () => downloads.cancel(task),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
        ),
      );
    });
  }
}
