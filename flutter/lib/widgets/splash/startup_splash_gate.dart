import '../../theme/screen_insets.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../l10n/app_localizations.dart';
import 'geonity_splash.dart';
import 'geonity_splash_vectors.dart';
import 'startup_content_ready.dart';

/// Overlays the existing Navigator; it never replaces or consumes initial routes.
class StartupSplashGate extends StatefulWidget {
  final Future<void> Function() initialize;
  final VoidCallback? onReady;
  final Widget child;
  final bool androidCentered;
  final Future<void> Function()? waitUntilVisible;
  final bool waitForInitialContent;
  const StartupSplashGate({
    super.key,
    required this.initialize,
    required this.child,
    this.onReady,
    this.androidCentered = false,
    this.waitUntilVisible,
    this.waitForInitialContent = false,
  });
  @override
  State<StartupSplashGate> createState() => _StartupSplashGateState();
}

class _StartupSplashGateState extends State<StartupSplashGate> {
  bool _ready = false;
  bool _removed = false;
  bool _error = false;
  bool _removalScheduled = false;
  int _attempt = 0;
  Timer? _dismissTimer;
  bool _nativeOwnsSplash = false;
  final _contentReady = Completer<void>();
  static const _fadeDuration = Duration(milliseconds: 240);
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    final attempt = ++_attempt;
    if (_error) setState(() => _error = false);
    try {
      // Local setup and the first native/Flutter handoff have a short deadline.
      // Initial route data is awaited separately; offline uploads never gate it.
      await Future.wait([
        widget.initialize(),
        (widget.waitUntilVisible ?? _waitForNativeSplash)(),
      ]).timeout(const Duration(seconds: 5));
      if (widget.waitForInitialContent) {
        // APIs have their own timeouts. A broken route must still expose a
        // bounded recovery state instead of retaining the native splash forever.
        await _contentReady.future.timeout(const Duration(seconds: 30));
      }
      if (!mounted || attempt != _attempt) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || attempt != _attempt) return;
        setState(() => _ready = true);
        if (_nativeOwnsSplash) {
          _remove();
          return;
        }
        // TickerMode can pause AnimatedOpacity and prevent onEnd indefinitely.
        // Initialization, rather than an animation callback, controls entry.
        _dismissTimer = Timer(
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : _fadeDuration,
          _remove,
        );
      });
      WidgetsBinding.instance.scheduleFrame();
    } catch (_) {
      if (mounted && attempt == _attempt) {
        setState(() => _error = true);
        unawaited(_releaseNativeSplash(animate: false));
      }
    }
  }

  Future<void> _waitForNativeSplash() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final result = await const MethodChannel(
        'geonity/startup',
      ).invokeMapMethod<String, dynamic>('waitForNativeSplash');
      _nativeOwnsSplash = result?['nativeOwnsSplash'] == true;
    } on MissingPluginException {
      // Other hosts and widget tests have no Android launch window.
    }
  }

  Future<void> _releaseNativeSplash({required bool animate}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await const MethodChannel(
        'geonity/startup',
      ).invokeMethod<void>('releaseNativeSplash', {'animate': animate});
    } on MissingPluginException {
      // Flutter-only hosts use the existing vector splash.
    }
  }

  void _remove() {
    if (!_ready || _removed || _removalScheduled) return;
    _removalScheduled = true;
    _dismissTimer?.cancel();
    // A zero-duration accessibility fade may finish during a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _removed = true);
      if (_nativeOwnsSplash) {
        // Paint the real destination under Android's still-animating splash.
        // The native view then fades directly into it, with no phase reset.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          unawaited(
            _releaseNativeSplash(
              animate: mounted && !MediaQuery.disableAnimationsOf(context),
            ),
          );
        });
        WidgetsBinding.instance.scheduleFrame();
      }
      widget.onReady?.call();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Keep Navigator at the same element location across splash removal.
        ExcludeSemantics(
          excluding: !_removed,
          child: IgnorePointer(
            ignoring: !_removed,
            child: NotificationListener<StartupContentReadyNotification>(
              onNotification: (_) {
                if (!_contentReady.isCompleted) _contentReady.complete();
                return true;
              },
              child: widget.child,
            ),
          ),
        ),
        if (!_removed && _error)
          Material(
            color: GeonitySplashVectors.background,
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const ScreenInsets.all(28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 340),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 220,
                          child: GeonitySplash(animate: false),
                        ),
                        Text(
                          AppLocalizations.of(context)!.splashStartupError,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _initialize,
                          child: Text(AppLocalizations.of(context)!.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        else if (!_removed)
          AbsorbPointer(
            child: AnimatedOpacity(
              opacity: _ready ? 0 : 1,
              duration: reduceMotion ? Duration.zero : _fadeDuration,
              onEnd: _remove,
              child: GeonitySplash(androidCentered: widget.androidCentered),
            ),
          ),
      ],
    );
  }
}
