// flutter test tool/render_splash_assets_test.dart
// Native launch bitmaps are generated from the SAME exact paths as Flutter.
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/widgets/splash/geonity_splash_artwork.dart';
import 'package:geonity/widgets/splash/geonity_splash_vectors.dart';

void main() {
  testWidgets(
    'render native static launch assets and real vector animation frames',
    (tester) async {
      final shadows = debugDisableShadows;
      debugDisableShadows = false;
      Future<void> render(
        String file, {
        required double scale,
        bool icon = false,
        double angle = 0,
      }) async {
        await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          canvas.scale(scale);
          final size = icon
              ? const Size(288, 288)
              : GeonitySplashVectors.designSize;
          if (icon) {
            canvas.translate(144 - 195.5, 144 - 369.5);
          } else {
            canvas.drawRect(
              Offset.zero & size,
              Paint()..color = GeonitySplashVectors.background,
            );
          }
          const GeonitySplashLogoPainter().paint(
            canvas,
            GeonitySplashVectors.designSize,
          );
          canvas.save();
          canvas.translate(247, 387);
          canvas.rotate(angle);
          canvas.translate(-247, -387);
          const GeonitySplashBluePainter().paint(
            canvas,
            GeonitySplashVectors.designSize,
          );
          canvas.restore();
          if (!icon)
            const GeonitySplashWordmarkPainter().paint(
              canvas,
              GeonitySplashVectors.designSize,
            );
          final picture = recorder.endRecording();
          final image = await picture.toImage(
            (size.width * scale).round(),
            (size.height * scale).round(),
          );
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          final target = File(file);
          await target.parent.create(recursive: true);
          await target.writeAsBytes(data!.buffer.asUint8List());
          image.dispose();
          picture.dispose();
        });
      }

      try {
        for (final (scale, suffix) in [(1.0, ''), (2.0, '@2x'), (3.0, '@3x')]) {
          await render(
            'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage$suffix.png',
            scale: scale,
          );
        }
        for (final (density, scale) in [
          ('mdpi', 1.0),
          ('hdpi', 1.5),
          ('xhdpi', 2.0),
          ('xxhdpi', 3.0),
          ('xxxhdpi', 4.0),
        ]) {
          await render(
            'android/app/src/main/res/drawable-$density/geonity_launch_logo.png',
            scale: scale,
            icon: true,
          );
        }
        await render('build/splash-review/static.png', scale: 1);
        // A real Flutter raster of every phase, not a GIF approximation of the logo.
        for (var i = 0; i < 120; i++) {
          await render(
            'build/splash-review/frames/${i.toString().padLeft(3, '0')}.png',
            scale: 1,
            angle: GeonitySplashMotion.angleAt(
              Duration(milliseconds: (i * 1000 / 30).round()),
            ),
          );
        }
      } finally {
        debugDisableShadows = shadows;
      }
    },
  );
}
