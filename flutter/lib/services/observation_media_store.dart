import 'dart:io';
import 'package:path/path.dart' as p;

/// Copies without changing scientific media. A queue row must never acknowledge
/// a missing, empty or partially copied attachment as successfully saved.
Future<File> persistObservationMedia(File source, Directory directory) async {
  final length = await source.length();
  if (length == 0) throw const FileSystemException('empty_observation_media');
  await directory.create(recursive: true);
  final name =
      '${DateTime.now().microsecondsSinceEpoch}_${p.basename(source.path)}';
  final partial = File('${directory.path}/$name.part');
  try {
    await source.openRead().pipe(partial.openWrite());
    if (await partial.length() != length) {
      throw const FileSystemException('incomplete_observation_media');
    }
    return await partial.rename('${directory.path}/$name');
  } catch (_) {
    if (await partial.exists()) await partial.delete();
    rethrow;
  }
}
