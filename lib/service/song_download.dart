import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

class DownloadProgress {
  final int received;
  final int total;
  final int bytesPerSecond;

  const DownloadProgress(this.received, this.total, this.bytesPerSecond);

  double? get fraction => total > 0 ? (received / total).clamp(0, 1) : null;
}

/// Writes only to the partial file. The caller publishes it after the stream
/// and file handle have both closed successfully.
Future<void> downloadAudio({
  required Dio dio,
  required Uri uri,
  required File partial,
  required CancelToken token,
  required void Function(DownloadProgress) onProgress,
}) async {
  var offset = await partial.exists() ? await partial.length() : 0;
  Future<Response<ResponseBody>> request() => dio.getUri<ResponseBody>(
    uri,
    cancelToken: token,
    options: Options(
      responseType: ResponseType.stream,
      headers: {
        'Accept-Encoding': 'identity',
        if (offset > 0) 'Range': 'bytes=$offset-',
      },
    ),
  );

  Response<ResponseBody> response;
  try {
    response = await request();
  } on DioException catch (error) {
    if (offset == 0 || error.response?.statusCode != 416) rethrow;
    offset = 0;
    response = await request();
  }

  final type = response.headers.value('content-type')?.toLowerCase() ?? '';
  if (type.contains('json') ||
      type.contains('xml') ||
      type.startsWith('text/')) {
    throw const FormatException('Expected audio data');
  }

  int total;
  if (response.statusCode == 206) {
    final range = RegExp(
      r'^bytes (\d+)-(\d+)/(\d+)$',
    ).firstMatch(response.headers.value('content-range') ?? '');
    if (range == null ||
        int.parse(range[1]!) != offset ||
        int.parse(range[2]!) + 1 != int.parse(range[3]!)) {
      throw const FormatException('Invalid audio range');
    }
    total = int.parse(range[3]!);
  } else if (response.statusCode == 200) {
    // Servers that ignore Range return the entire song. Never append it.
    offset = 0;
    total = response.data!.contentLength;
  } else {
    throw const FormatException('Unexpected audio response');
  }

  final file = await partial.open(
    mode: offset > 0 ? FileMode.append : FileMode.write,
  );
  var received = offset;
  var lastReceived = offset;
  final clock = Stopwatch()..start();
  onProgress(DownloadProgress(received, total, 0));
  final timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
    final elapsed = clock.elapsedMilliseconds;
    if (elapsed == 0) return;
    final speed = ((received - lastReceived) * 1000 / elapsed).round();
    lastReceived = received;
    clock.reset();
    onProgress(DownloadProgress(received, total, speed));
  });
  try {
    await for (final chunk in response.data!.stream) {
      if (token.isCancelled) return;
      await file.writeFrom(chunk);
      received += chunk.length;
    }
    if (received == 0 || (total >= 0 && received != total)) {
      throw const FormatException('Incomplete audio file');
    }
  } finally {
    timer.cancel();
    await file.close();
    onProgress(DownloadProgress(received, total, 0));
  }
}
