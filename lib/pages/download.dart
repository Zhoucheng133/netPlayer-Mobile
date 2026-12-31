import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/pages/components/download_task_tile.dart';
import 'package:netplayer_mobile/pages/components/empty.dart';
import 'package:netplayer_mobile/pages/components/multi_option.dart';
import 'package:netplayer_mobile/pages/components/playing_bar.dart';
import 'package:netplayer_mobile/pages/components/song_item_download.dart';
import 'package:netplayer_mobile/pages/components/title_area.dart';
import 'package:netplayer_mobile/variables/download_var.dart';
import 'package:netplayer_mobile/variables/player_var.dart';
import 'package:netplayer_mobile/variables/settings_var.dart';
import 'package:scroll_to_index/scroll_to_index.dart';

class Download extends StatefulWidget {
  final bool showPlayingBar;

  const Download({super.key, this.showPlayingBar = false});

  @override
  State<Download> createState() => _DownloadState();
}

class _DownloadState extends State<Download> {
  final SettingsVar s = Get.find();
  final DownloadVar downloadVar = Get.find();
  final PlayerVar pl = Get.find();
  final controller = AutoScrollController();
  final selected = <Map>[];
  bool showAppbarTitle = false;
  late bool showTasks;

  @override
  void initState() {
    super.initState();
    showTasks = downloadVar.tasks.isNotEmpty;
    controller.addListener(() {
      final visible = controller.offset > 60;
      if (showAppbarTitle != visible) setState(() => showAppbarTitle = visible);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    WidgetsBinding.instance.addPostFrameCallback((_) => clearSelection());
    super.dispose();
  }

  void clearSelection() {
    s.selectList.clear();
    s.selectMode.value = false;
    selected.clear();
  }

  void toggleSelect(Map target) {
    setState(() {
      if (!selected.remove(target)) selected.add(target);
    });
  }

  Widget modeButton(bool tasks, IconData icon) {
    final active = showTasks == tasks;
    return Semantics(
      selected: active,
      child: IconButton(
        tooltip: (tasks ? 'downloading' : 'downloaded').tr,
        onPressed: () {
          if (active) return;
          clearSelection();
          controller.jumpTo(0);
          setState(() => showTasks = tasks);
        },
        icon: Badge.count(
          count: downloadVar.tasks.length,
          isLabelVisible: tasks && downloadVar.tasks.isNotEmpty,
          backgroundColor: s.themeAccentColor,
          child: Icon(
            icon,
            size: 30,
            color: active
                ? (s.darkMode.value ? Colors.white : Colors.black)
                : (s.darkMode.value ? Colors.grey[500] : Colors.grey[300]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final background = s.darkMode.value ? s.bgColor1 : Colors.grey[100];
      final surface = s.darkMode.value ? s.bgColor2 : Colors.white;
      final tasks = downloadVar.tasks.values.toList();
      final songs = downloadVar.downloadList;
      final count = showTasks ? tasks.length : songs.length;
      final mode = (showTasks ? 'downloading' : 'downloaded').tr;
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          backgroundColor: background,
          scrolledUnderElevation: 0,
          toolbarHeight: 70,
          centerTitle: false,
          title: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: showAppbarTitle ? Text(mode) : null,
          ),
          actions: [
            if (!showTasks) ...[
              if (s.selectMode.value) ...[
                TextButton(
                  onPressed: () => setState(clearSelection),
                  child: Text('unselect'.tr),
                ),
                MultiOption(
                  fromPlaylist: false,
                  listId: '',
                  fromDownload: true,
                  target: selected,
                ),
              ] else
                IconButton(
                  onPressed: pl.nowPlay['playFrom'] == 'download'
                      ? () => controller.scrollToIndex(
                          pl.nowPlay['index'],
                          preferPosition: AutoScrollPosition.middle,
                        )
                      : null,
                  icon: const Icon(Icons.my_location_rounded, size: 20),
                ),
              const SizedBox(width: 10),
            ],
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: CupertinoScrollbar(
                controller: controller,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  controller: controller,
                  slivers: [
                    SliverToBoxAdapter(
                      child: TitleArea(
                        title: 'download'.tr,
                        subtitle: '$mode · $count ${"songsEnd".tr}',
                        actions: [
                          modeButton(false, Icons.download_done_rounded),
                          modeButton(true, Icons.downloading_rounded),
                        ],
                      ),
                    ),
                    SliverList.builder(
                      itemCount: count,
                      itemBuilder: (context, index) {
                        if (showTasks) {
                          final task = tasks[index];
                          return DownloadTaskTile(
                            key: ValueKey(task.id),
                            task: task,
                          );
                        }
                        final song = songs[index].getInfo();
                        return AutoScrollTag(
                          controller: controller,
                          index: index,
                          key: ValueKey(index),
                          child: SongItemDownload(
                            index: index,
                            item: song,
                            onSelected: (value) => toggleSelect(value),
                            selected: selected.contains(song),
                          ),
                        );
                      },
                    ),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ColoredBox(
                        color: surface,
                        child: count == 0 ? const Empty() : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (widget.showPlayingBar) const PlayingBar(),
          ],
        ),
      );
    });
  }
}
