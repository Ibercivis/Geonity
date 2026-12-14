import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'native-to-Flutter handoff preserves G center and scale within rasterization tolerance',
    (tester) async {
      await tester.runAsync(() async {
        Future<Map<String, int>> bounds(String file) async {
          final codec = await ui.instantiateImageCodec(
            await File('build/splash-review/$file.png').readAsBytes(),
          );
          final image = (await codec.getNextFrame()).image;
          codec.dispose();
          final bytes = (await image.toByteData())!.buffer.asUint8List();
          final left = (image.width * .2).floor(),
              top = (image.height * .35).floor();
          final width = (image.width * .55).floor(),
              height = (image.height * .3).floor();
          final mask = Uint8List(width * height);
          for (var y = 0; y < height; y++) {
            for (var x = 0; x < width; x++) {
              final pixel = ((y + top) * image.width + x + left) * 4;
              if (bytes[pixel] >= 245 &&
                  bytes[pixel + 1] >= 245 &&
                  bytes[pixel + 2] >= 245)
                mask[y * width + x] = 1;
            }
          }
          Map<String, int> largest = {'area': 0};
          for (var origin = 0; origin < mask.length; origin++) {
            if (mask[origin] == 0) continue;
            mask[origin] = 0;
            final queue = <int>[origin];
            var x1 = width, x2 = 0, y1 = height, y2 = 0;
            for (var head = 0; head < queue.length; head++) {
              final point = queue[head], x = point % width, y = point ~/ width;
              if (x < x1) x1 = x;
              if (x > x2) x2 = x;
              if (y < y1) y1 = y;
              if (y > y2) y2 = y;
              for (final next in [
                if (x > 0) point - 1,
                if (x + 1 < width) point + 1,
                if (y > 0) point - width,
                if (y + 1 < height) point + width,
              ]) {
                if (mask[next] != 0) {
                  mask[next] = 0;
                  queue.add(next);
                }
              }
            }
            if (queue.length > largest['area']!)
              largest = {
                'left': left + x1,
                'top': top + y1,
                'right': left + x2,
                'bottom': top + y2,
                'area': queue.length,
              };
          }
          image.dispose();
          return largest;
        }

        final native = await bounds('android-handoff-01');
        final flutter = await bounds('android-handoff-03');
        expect(native['area'], greaterThan(1000));
        expect(flutter['area'], greaterThan(1000));
        await File('build/splash-review/android-alignment.json').writeAsString(
          const JsonEncoder.withIndent('  ').convert({
            'scope':
                'largest white connected component (G) in clean native / Flutter captures',
            'native': native,
            'flutter': flutter,
            'center_tolerance_physical_pixels': 1,
            'edge_tolerance_physical_pixels': 3,
            'note':
                'Native density-scaled PNG vs Flutter vector AA: solid-white core edges can differ slightly.',
          }),
        );
        for (final edge in ['left', 'top', 'right', 'bottom']) {
          expect(flutter[edge], closeTo(native[edge]!, 3));
        }
        for (final edges in [
          ['left', 'right'],
          ['top', 'bottom'],
        ]) {
          final nativeCenter = (native[edges[0]]! + native[edges[1]]!) / 2;
          final flutterCenter = (flutter[edges[0]]! + flutter[edges[1]]!) / 2;
          expect(flutterCenter, closeTo(nativeCenter, 1));
        }
      });
    },
  );
}
