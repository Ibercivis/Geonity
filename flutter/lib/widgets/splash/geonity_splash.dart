import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'geonity_splash_artwork.dart';
import 'geonity_splash_vectors.dart';

class GeonitySplash extends StatefulWidget {
  final bool androidCentered;
  final bool animate;
  const GeonitySplash({
    super.key,
    this.androidCentered = false,
    this.animate = true,
  });
  @override
  State<GeonitySplash> createState() => _GeonitySplashState();
}

class _GeonitySplashState extends State<GeonitySplash>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _angle = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Duration _base = Duration.zero;
  Duration _last = Duration.zero;
  bool _reduceMotion = false;
  bool _foreground = true;
  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      _last = elapsed;
      _angle.value =
          GeonitySplashMotion.angleAt(_base + elapsed) % (2 * math.pi);
    });
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion =
        MediaQuery.disableAnimationsOf(context) || !TickerMode.of(context);
    _updateMotion();
  }

  @override
  void didUpdateWidget(covariant GeonitySplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateMotion();
  }

  void _updateMotion() {
    final shouldRun = !_reduceMotion && _foreground && widget.animate;
    if (shouldRun && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
    if (!shouldRun && _ticker.isActive) {
      _ticker.stop();
      _base += _last;
      _last = Duration.zero;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _updateMotion();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _angle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: GeonitySplashVectors.background,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarContrastEnforced: false,
      systemStatusBarContrastEnforced: false,
    ),
    child: Semantics(
      label: 'Geonity',
      image: true,
      child: ExcludeSemantics(
        child: GeonitySplashArtwork(
          angle: _angle,
          androidCentered: widget.androidCentered,
        ),
      ),
    ),
  );
}
