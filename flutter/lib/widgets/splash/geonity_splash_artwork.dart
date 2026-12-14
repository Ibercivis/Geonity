import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'geonity_splash_vectors.dart';

/// Velocity ramps once, from 4% to cruise, with zero acceleration at both ends.
/// Integrating smoothstep makes phase AND velocity continuous at 800 ms.
abstract final class GeonitySplashMotion {
  static const rampSeconds = .8;
  static const revolutionSeconds = 1.2;
  static const initialSpeedFraction = .04;
  static double angleAt(Duration elapsed) {
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    final u = (t / rampSeconds).clamp(0.0, 1.0);
    final ramp =
        initialSpeedFraction * math.min(t, rampSeconds) +
        (1 - initialSpeedFraction) *
            rampSeconds *
            (u * u * u - .5 * u * u * u * u);
    final turns = (ramp + math.max(0, t - rampSeconds)) / revolutionSeconds;
    return -2 *
        math.pi *
        turns; // Negative angles are counterclockwise in Flutter.
  }
}

class GeonitySplashLogoPainter extends CustomPainter {
  final Offset sourceOrigin;
  const GeonitySplashLogoPainter({this.sourceOrigin = Offset.zero});
  void _shape(Canvas canvas, Path path, Rect clip) {
    canvas.save();
    canvas.clipRect(clip);
    canvas.translate(4, 4);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0x99000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.restore();
    canvas.drawPath(path, Paint()..color = GeonitySplashVectors.white);
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(-sourceOrigin.dx, -sourceOrigin.dy);
    _shape(
      canvas,
      GeonitySplashVectors.path0,
      const Rect.fromLTWH(103, 311, 117.102, 125),
    );
    _shape(
      canvas,
      GeonitySplashVectors.path1,
      const Rect.fromLTWH(206, 346, 90, 90),
    );
  }

  @override
  bool shouldRepaint(GeonitySplashLogoPainter oldDelegate) => false;
}

class GeonitySplashBluePainter extends CustomPainter {
  final Offset sourceOrigin;
  const GeonitySplashBluePainter({this.sourceOrigin = Offset.zero});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(-sourceOrigin.dx, -sourceOrigin.dy);
    final paint = Paint()..color = GeonitySplashVectors.blue;
    canvas.drawPath(GeonitySplashVectors.path2, paint);
    canvas.drawPath(GeonitySplashVectors.path3, paint);
  }

  @override
  bool shouldRepaint(GeonitySplashBluePainter oldDelegate) => false;
}

class GeonitySplashWordmarkPainter extends CustomPainter {
  final Offset sourceOrigin;
  const GeonitySplashWordmarkPainter({this.sourceOrigin = Offset.zero});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(-sourceOrigin.dx, -sourceOrigin.dy);
    final paint = Paint()..color = Colors.white;
    for (final path in GeonitySplashVectors.wordmark) {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(GeonitySplashWordmarkPainter oldDelegate) => false;
}

/// Unchanged vector paths. The blue pair is one composited, rotating layer.
class GeonitySplashArtwork extends StatelessWidget {
  final ValueListenable<double> angle;
  final bool androidCentered;
  const GeonitySplashArtwork({
    super.key,
    required this.angle,
    this.androidCentered = false,
  });

  Widget _logo() => Stack(
    clipBehavior: Clip.none,
    children: [
      const Positioned(
        left: 103,
        top: 311,
        width: 193,
        height: 125,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: GeonitySplashLogoPainter(sourceOrigin: Offset(103, 311)),
          ),
        ),
      ),
      Positioned(
        left: 212,
        top: 352,
        width: 70,
        height: 70,
        child: AnimatedBuilder(
          animation: angle,
          child: const RepaintBoundary(
            child: CustomPaint(
              painter: GeonitySplashBluePainter(sourceOrigin: Offset(212, 352)),
            ),
          ),
          builder: (context, child) => Transform.rotate(
            key: const ValueKey('splash-blue-rotation'),
            angle: angle.value,
            child: child,
          ),
        ),
      ),
    ],
  );

  Widget _canvas(Widget child) =>
      SizedBox(width: 390, height: 844, child: child);
  Widget _wordmark() => const Stack(
    children: [
      Positioned(
        left: 142,
        top: 651.939,
        width: 106.407,
        height: 48.262,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: GeonitySplashWordmarkPainter(
              sourceOrigin: Offset(142, 651.939),
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: GeonitySplashVectors.background,
    child: LayoutBuilder(
      builder: (context, constraints) {
        if (!androidCentered) {
          return Center(
            child: FittedBox(
              fit: BoxFit.contain,
              child: _canvas(
                Stack(
                  children: [
                    Positioned.fill(child: _logo()),
                    Positioned.fill(child: _wordmark()),
                  ],
                ),
              ),
            ),
          );
        }
        // Android's native splash icon uses a fixed dp frame, centered in the window.
        // Match it exactly instead of jumping to a second logo position in Flutter.
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final scale = math
            .min(1.0, math.min((width - 32) / 173, (height - 48) / 105))
            .clamp(.1, 1.0);
        final originX = width / 2 - 195.5 * scale;
        final originY = height / 2 - 369.5 * scale;
        final bottom = MediaQuery.paddingOf(context).bottom + 24;
        final logoBottom = height / 2 + 52.5 * scale;
        final available = math.max(8.0, height - bottom - logoBottom - 20);
        final textScale = math.min(scale, available / 48.262);
        final textTop = math.min(
          originY + 651.939 * scale,
          height - bottom - 48.262 * textScale,
        );
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: originX,
              top: originY,
              width: 390 * scale,
              height: 844 * scale,
              child: FittedBox(child: _canvas(_logo())),
            ),
            Positioned(
              left: width / 2 - 195.5 * textScale,
              top: textTop - 651.939 * textScale,
              width: 390 * textScale,
              height: 844 * textScale,
              child: FittedBox(child: _canvas(_wordmark())),
            ),
          ],
        );
      },
    ),
  );
}
