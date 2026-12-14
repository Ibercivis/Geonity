import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../utils/thumbnail_decode.dart';

/// The initial visible route has painted its data, offline content or error UI.
class StartupContentReadyNotification extends Notification {}

/// Reports readiness after painting, and only for the visible page route.
/// Hidden Home must not dismiss the splash above a cold-start project link.
class StartupContentReady extends StatefulWidget {
  final bool ready;
  final Widget child;
  final Iterable<String> imageUrls;
  const StartupContentReady({
    super.key,
    required this.ready,
    required this.child,
    this.imageUrls = const [],
  });

  @override
  State<StartupContentReady> createState() => _StartupContentReadyState();
}

class _StartupContentReadyState extends State<StartupContentReady> {
  bool _reported = false;
  bool _scheduled = false;

  void _reportAfterPaint() {
    if (_reported || _scheduled || !widget.ready) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        if (!mounted || !widget.ready || _reported) return;
        if (ModalRoute.of(context)?.isCurrent == false) return;
        final urls = widget.imageUrls
            .where((url) => url.trim().isNotEmpty)
            .toSet()
            .take(4);
        if (urls.isNotEmpty) {
          final width = thumbnailDecodeWidth(
            context,
            MediaQuery.sizeOf(context).width,
          );
          try {
            await Future.wait(
              urls.map(
                (url) => precacheImage(
                  ResizeImage.resizeIfNeeded(
                    width,
                    null,
                    CachedNetworkImageProvider(url),
                  ),
                  context,
                  onError: (_, _) {},
                ),
              ),
            ).timeout(const Duration(seconds: 3));
          } catch (_) {
            // Optional covers must never trap offline users behind the splash.
          }
        }
        if (!mounted || !widget.ready || _reported) return;
        if (ModalRoute.of(context)?.isCurrent == false) return;
        _reported = true;
        StartupContentReadyNotification().dispatch(context);
      } finally {
        _scheduled = false;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Subscribe to current-route changes even while data is still loading.
    ModalRoute.of(context);
    _reportAfterPaint();
  }

  @override
  void didUpdateWidget(covariant StartupContentReady oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reportAfterPaint();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
