// Compare independently rendered original SVG (Chrome) and Flutter path output.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Flutter artwork matches the independently rendered original SVG',
    (tester) async {
      await tester.runAsync(() async {
        Future<ui.Image> decode(String name) async {
          final codec = await ui.instantiateImageCodec(
            await File('build/splash-review/$name.png').readAsBytes(),
          );
          final image = (await codec.getNextFrame()).image;
          codec.dispose();
          return image;
        }

        final original = await decode('svg-reference');
        final flutter = await decode('static');
        expect(original.width, 390);
        expect(original.height, 844);
        expect(flutter.width, original.width);
        expect(flutter.height, original.height);
        final first = (await original.toByteData())!.buffer.asUint8List();
        final second = (await flutter.toByteData())!.buffer.asUint8List();
        var total = 0;
        var different = 0;
        var maximum = 0;
        for (var offset = 0; offset < first.length; offset += 4) {
          var changed = false;
          for (var channel = 0; channel < 3; channel++) {
            final delta = (first[offset + channel] - second[offset + channel])
                .abs();
            total += delta;
            if (delta > maximum) maximum = delta;
            changed |= delta != 0;
          }
          if (changed) different++;
        }
        final mean = total / (original.width * original.height * 3);
        final report = {
          'reference': 'original SVG rendered by Chrome',
          'comparison':
              'Flutter exact paths, including approximated Gaussian shadows',
          'width': 390,
          'height': 844,
          'mean_absolute_rgb_difference_0_255': mean,
          'maximum_channel_difference': maximum,
          'pixels_with_any_rgb_difference': different,
        };
        await File(
          'build/splash-review/svg-parity.json',
        ).writeAsString(const JsonEncoder.withIndent('  ').convert(report));
        expect(
          mean,
          lessThan(1),
          reason:
              'Rasterizers may differ at antialiased edges and shadow filters.',
        );
        original.dispose();
        flutter.dispose();
      });
    },
  );
}
