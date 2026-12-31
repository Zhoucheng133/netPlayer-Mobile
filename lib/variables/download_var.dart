import 'dart:async';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:netplayer_mobile/service/song_download.dart';
import 'package:netplayer_mobile/variables/player_var.dart';
import 'package:netplayer_mobile/variables/user_var.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class DownloadItem {
  final String filePath;
  final String id;
  final String? title;
  final String? artist;

  DownloadItem(this.filePath, {this.title, this.artist})
    : id = path.basenameWithoutExtension(filePath).split('_').skip(1).join('_');

  late final Map _info = _readInfo();

  Map getInfo() => _info;

  Map _readInfo() {
    AudioMetadata? metadata;
    try {
      metadata = readMetadata(File(filePath), getImage: false);
    } on Exception {
      // Some streams have no readable tags.
    }
    return {
      'id': id,
      'album': metadata?.album ?? '',
      'artist': metadata?.artist ?? artist ?? '',
      'title': metadata?.title ?? title ?? id,
      'duration': metadata?.duration?.inSeconds ?? 0,
      'filePath': filePath,
    };
  }
}

enum DownloadStatus { queued, downloading, paused, failed }

class DownloadTask {
  final String id;
  final String title;
  final String artist;
  final status = DownloadStatus.queued.obs;
  final progress = const DownloadProgress(0, -1, 0).obs;
  bool get canPause =>
      status.value == DownloadStatus.downloading ||
      status.value == DownloadStatus.queued;

  final String _filename;
  CancelToken? _token;
  File? _partial;

  DownloadTask(this.id, this.title, this.artist)
    : _filename = '${DateTime.now().microsecondsSinceEpoch}_$id.mp3';
}

class DownloadVar {
  final UserVar u = Get.find();
  final PlayerVar p = Get.find();
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  // Only completed files may be used by the offline player.
  final downloadList = <DownloadItem>[].obs;
  final tasks = <String, DownloadTask>{}.obs;
  int _running = 0;

  void refreshDownloadList() {
    if (p.nowPlay['id'] == '' || p.nowPlay['playFrom'] != 'download') return;
    final index = downloadList.indexWhere((item) => item.id == p.nowPlay['id']);
    if (index == -1) {
      p.handler.stop();
    } else {
      p.nowPlay['index'] = index;
      p.nowPlay['list'] = downloadList.map((item) => item.getInfo()).toList();
    }
  }

  Future<Directory> getDownloadDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory(path.join(dir.path, 'downloads')).create(recursive: true);
  }

  Future<void> getDownloadList() async {
    final dir = await getDownloadDir();
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    downloadList.assignAll(files.map((file) => DownloadItem(file.path)));
  }

  bool isDownloaded(String id) => downloadList.any((item) => item.id == id);

  bool canDownload(String id) =>
      id.isNotEmpty && !tasks.containsKey(id) && !isDownloaded(id);

  Future<void> delete(Map target) async {
    final file = File(target['filePath']);
    if (await file.exists()) await file.delete();
    downloadList.removeWhere((item) => item.id == target['id']);
    refreshDownloadList();
  }

  void downloadSong(Map song) {
    final String id = song['id'];
    if (!canDownload(id)) return;
    tasks[id] = DownloadTask(id, song['title'] ?? id, song['artist'] ?? '');
    _pump();
  }

  void pause(DownloadTask task) {
    if (!task.canPause) return;
    task.status.value = DownloadStatus.paused;
    task._token?.cancel();
  }

  void resume(DownloadTask task) {
    if (task.canPause) return;
    task.status.value = DownloadStatus.queued;
    _pump();
  }

  void cancel(DownloadTask task) {
    if (tasks[task.id] != task) return;
    tasks.remove(task.id);
    if (task._token != null) {
      task._token!.cancel();
    } else {
      unawaited(_discard(task));
    }
  }

  void cancelAll() {
    for (final task in tasks.values.toList()) {
      cancel(task);
    }
  }

  Future<void> _discard(DownloadTask task) async {
    try {
      await task._partial?.delete();
    } on FileSystemException {
      // Temporary files may already have been cleared by the OS.
    }
  }

  void _pump() {
    for (final task in tasks.values) {
      if (_running >= 3) break;
      // A quick resume must wait for the previous file handle to close.
      if (task.status.value == DownloadStatus.queued && task._token == null) {
        _running++;
        task.status.value = DownloadStatus.downloading;
        unawaited(_run(task));
      }
    }
  }

  Future<void> _run(DownloadTask task) async {
    final token = task._token = CancelToken();
    try {
      final uri = Uri.parse('${u.url.value}/rest/stream').replace(
        queryParameters: {
          'v': '1.12.0',
          'c': 'netPlayer',
          'f': 'json',
          'u': u.username.value,
          't': u.token.value,
          's': u.salt.value,
          'id': task.id,
        },
      );
      final tempDir = await getTemporaryDirectory();
      final partial = task._partial = File(
        path.join(tempDir.path, '${task._filename}.downloading'),
      );
      if (token.isCancelled) return;
      await downloadAudio(
        dio: dio,
        uri: uri,
        partial: partial,
        token: token,
        onProgress: (value) => task.progress.value = value,
      );
      if (token.isCancelled) return;
      final dir = await getDownloadDir();
      if (token.isCancelled) return;
      final file = partial.renameSync(path.join(dir.path, task._filename));
      task._partial = null;
      downloadList.add(
        DownloadItem(file.path, title: task.title, artist: task.artist),
      );
      tasks.remove(task.id);
      refreshDownloadList();
    } on Exception {
      if (!token.isCancelled) {
        token.cancel();
        task.status.value = DownloadStatus.failed;
      }
    } finally {
      task._token = null;
      _running--;
      if (token.isCancelled && tasks[task.id] != task) {
        unawaited(_discard(task));
      }
      _pump();
    }
  }
}
