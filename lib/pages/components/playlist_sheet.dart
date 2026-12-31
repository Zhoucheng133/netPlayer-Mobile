import 'package:flutter/material.dart';
import 'package:get/get.dart';

Future<String?> showPlaylistSheet(
  BuildContext context,
  List<dynamic> playlists, {
  bool searchOnly = false,
}) {
  final entries = [
    for (final item in playlists)
      (id: item['id'] as String, name: item['name'] as String),
  ];
  var query = '';
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: FractionallySizedBox(
          heightFactor: .85,
          child: StatefulBuilder(
            builder: (context, setState) {
              final matches = entries
                  .where((item) => item.name.toLowerCase().contains(query))
                  .toList();
              return Column(
                children: [
                  Text(
                    searchOnly ? 'searchPlaylists'.tr : 'addToPlaylist'.tr,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      autofocus: searchOnly,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: searchOnly ? 'playlistName'.tr : 'search'.tr,
                        prefixIcon: const Icon(Icons.search),
                      ),
                      onChanged: (value) =>
                          setState(() => query = value.trim().toLowerCase()),
                    ),
                  ),
                  Expanded(
                    child: matches.isEmpty
                        ? Center(
                            child: Text(
                              entries.isEmpty
                                  ? 'noPlaylist'.tr
                                  : 'searchEmpty'.tr,
                            ),
                          )
                        : ListView.builder(
                            key: ValueKey(query),
                            keyboardDismissBehavior:
                                ScrollViewKeyboardDismissBehavior.onDrag,
                            itemCount: matches.length,
                            itemBuilder: (context, index) {
                              final item = matches[index];
                              return ListTile(
                                leading: const Icon(Icons.queue_music_rounded),
                                title: Text(item.name),
                                onTap: () => Navigator.pop(context, item.id),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
