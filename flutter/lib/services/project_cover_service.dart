import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

/// Reject incomplete source data before acknowledging a saved project cover.
Future<void> validateProjectCover(File file) async {
  final bytes = await file.readAsBytes();
  if (bytes.isEmpty) throw const FormatException('empty_cover');
  if (bytes.length > 2 && bytes[0] == 0xff && bytes[1] == 0xd8) {
    var closed = false;
    for (var i = bytes.length - 2; i >= 2; i--) {
      if (bytes[i] == 0xff && bytes[i + 1] == 0xd9) {
        closed = true;
        break;
      }
    }
    if (!closed) throw const FormatException('incomplete_jpeg');
  }
  final codec = await ui.instantiateImageCodec(
    bytes,
    targetWidth: 1600,
    allowUpscaling: false,
  );
  try {
    final frame = await codec.getNextFrame();
    frame.image.dispose();
  } finally {
    codec.dispose();
  }
}

/// Always uses a unique JPEG target: the old compressor kept .png/.heic names
/// while encoding JPEG and bypassed all validation for files under 2 MB.
Future<File> prepareProjectCover(File source) async {
  final bytes = await source.readAsBytes();
  if (bytes.isEmpty) throw const FormatException('empty_cover');
  // A truncated JPEG cannot be repaired by relabeling or a placeholder.
  if (bytes.length > 2 && bytes[0] == 0xff && bytes[1] == 0xd8) {
    await validateProjectCover(source);
  }
  final temp = await getTemporaryDirectory();
  final target =
      '${temp.path}/project_cover_${DateTime.now().microsecondsSinceEpoch}.jpg';
  File prepared;
  try {
    final result = await FlutterImageCompress.compressAndGetFile(
      source.path,
      target,
      quality: 85,
      minWidth: 1600,
      minHeight: 1600,
      format: CompressFormat.jpeg,
    );
    if (result == null) throw const FormatException('cover_conversion');
    prepared = File(result.path);
  } catch (_) {
    // An already supported PNG/JPEG/WebP can be kept when native conversion is
    // unavailable. Unsupported formats and corrupt files never reach storage.
    await validateProjectCover(source);
    prepared = source;
  }
  await validateProjectCover(prepared);
  return prepared;
}
