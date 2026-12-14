import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import '../theme/screen_insets.dart';
import '../widgets/splash/startup_content_ready.dart';

/// Local, permission-free welcome. PageController owns gestures; no timer pages
/// or repeating animations run in the actual application.
class OnboardingScreen extends StatefulWidget {
  static const background = Color(0xFFF4F8FF);
  static const ink = Color(0xFF061128);
  static const pageDuration = Duration(milliseconds: 400);
  static const pageCurve = Curves.easeInOutCubic;
  static const illustrations = [
    'assets/onboarding/01-earth.png',
    'assets/onboarding/02-explore.png',
    'assets/onboarding/03-observe.png',
    'assets/onboarding/04-create.png',
  ];
  final Future<void> Function(bool skipped) onFinish;
  final PageController? pageController;
  final Widget Function(BuildContext, int)? illustrationBuilder;
  const OnboardingScreen({
    super.key,
    required this.onFinish,
    this.pageController,
    this.illustrationBuilder,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final _pages = widget.pageController ?? PageController();
  final Map<int, ImageProvider> _images = {};
  int _index = 0;
  bool _moving = false;
  bool _saving = false;
  bool _saveFailed = false;
  bool _firstReady = false;
  bool _prepared = false;
  int? _preparedWidth;

  int get _decodeWidth {
    final pixels =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .ceil();
    // Android can report a zero viewport before its first layout. Never retain
    // a tiny decode from that frame for the whole welcome session.
    return pixels <= 0 ? 1024 : pixels.clamp(320, 1024);
  }

  bool get _reduceMotion =>
      MediaQuery.disableAnimationsOf(context) ||
      MediaQuery.accessibleNavigationOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_prepared || _preparedWidth != _decodeWidth) {
      _prepared = true;
      _preparedWidth = _decodeWidth;
      unawaited(_prepare(_index, first: true));
    }
  }

  ImageProvider _image(int index) {
    final width = _decodeWidth;
    final previous = _images[index];
    if (previous is ResizeImage && previous.width == width) return previous;
    if (previous != null) unawaited(previous.evict());
    return _images[index] = ResizeImage(
      AssetImage(OnboardingScreen.illustrations[index]),
      width: width,
    );
  }

  Future<void> _prepare(int index, {bool first = false}) async {
    if (widget.illustrationBuilder == null) {
      try {
        await precacheImage(_image(index), context, onError: (_, _) {});
      } catch (_) {
        // The local fallback remains usable if an asset cannot be decoded.
      }
    }
    if (!mounted) return;
    if (first) setState(() => _firstReady = true);
    if (index < 3 && widget.illustrationBuilder == null) {
      unawaited(precacheImage(_image(index + 1), context, onError: (_, _) {}));
    }
  }

  Future<void> _advance() async {
    if (_moving || _saving) return;
    if (_index == 3) return _finish(false);
    setState(() => _moving = true);
    try {
      if (_reduceMotion) {
        _pages.jumpToPage(_index + 1);
      } else {
        await _pages.animateToPage(
          _index + 1,
          duration: OnboardingScreen.pageDuration,
          curve: OnboardingScreen.pageCurve,
        );
      }
    } finally {
      if (mounted) setState(() => _moving = false);
    }
  }

  Future<void> _finish(bool skipped) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await widget.onFinish(skipped);
    } catch (_) {
      if (mounted) setState(() => _saveFailed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    if (widget.pageController == null) _pages.dispose();
    for (final image in _images.values) {
      unawaited(image.evict());
    }
    super.dispose();
  }

  double get _position =>
      _pages.hasClients && _pages.position.hasContentDimensions
      ? (_pages.page ?? _index.toDouble())
      : _index.toDouble();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final titles = [
      l.onboardingTitle1,
      l.onboardingTitle2,
      l.onboardingTitle3,
      l.onboardingTitle4,
    ];
    final descriptions = [
      l.onboardingBody1,
      l.onboardingBody2,
      l.onboardingBody3,
      l.onboardingBody4,
    ];
    return StartupContentReady(
      ready: _firstReady,
      child: Theme(
        data: AppTheme.light,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: OnboardingScreen.background,
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const ScreenInsets.fromLTRB(24, 12, 24, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: MediaQuery.withNoTextScaling(
                                child: const _WelcomeWordmark(),
                              ),
                            ),
                          ),
                        ),
                        if (_index < 3)
                          TextButton(
                            key: const ValueKey('onboarding-skip'),
                            onPressed: _saving ? null : () => _finish(true),
                            child: Text(l.onboardingSkip),
                          )
                        else
                          const SizedBox(width: 48, height: 48),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final imageHeight = (constraints.maxHeight * .52).clamp(
                          150.0,
                          350.0,
                        );
                        return PageView.builder(
                          key: const ValueKey('onboarding-pages'),
                          controller: _pages,
                          itemCount: 4,
                          physics: _saving
                              ? const NeverScrollableScrollPhysics()
                              : null,
                          onPageChanged: (index) {
                            setState(() => _index = index);
                            unawaited(_prepare(index));
                          },
                          itemBuilder: (context, index) => AnimatedBuilder(
                            animation: _pages,
                            child: ExcludeSemantics(
                              excluding: index != _index,
                              child: SingleChildScrollView(
                                key: PageStorageKey('onboarding-copy-$index'),
                                padding: const ScreenInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: constraints.maxHeight,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      TweenAnimationBuilder<double>(
                                        key: ValueKey(
                                          'onboarding-art-$index-${index == _index}',
                                        ),
                                        tween: Tween(
                                          begin:
                                              index == _index && !_reduceMotion
                                              ? 0
                                              : 1,
                                          end: 1,
                                        ),
                                        duration: _reduceMotion
                                            ? Duration.zero
                                            : const Duration(milliseconds: 500),
                                        curve: Curves.easeOutCubic,
                                        child: SizedBox(
                                          height: imageHeight,
                                          width: double.infinity,
                                          child:
                                              widget.illustrationBuilder?.call(
                                                context,
                                                index,
                                              ) ??
                                              Image(
                                                image: _image(index),
                                                fit: BoxFit.contain,
                                                excludeFromSemantics: true,
                                                errorBuilder: (_, _, _) =>
                                                    const Icon(
                                                      AppIcons.science,
                                                      size: 80,
                                                      color:
                                                          OnboardingScreen.ink,
                                                    ),
                                              ),
                                        ),
                                        builder: (_, value, child) => Opacity(
                                          opacity: value,
                                          alwaysIncludeSemantics: true,
                                          child: Transform.translate(
                                            offset: Offset(0, 10 * (1 - value)),
                                            child: Transform.scale(
                                              scale: .97 + .03 * value,
                                              child: child,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      Semantics(
                                        header: true,
                                        child: Text(
                                          titles[index],
                                          key: ValueKey(
                                            'onboarding-title-$index',
                                          ),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            fontSize: 29,
                                            height: 1.12,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: -.6,
                                            color: OnboardingScreen.ink,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        descriptions[index],
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          height: 1.45,
                                          color: Color(0xFF596780),
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            builder: (_, child) {
                              final distance = (_position - index).abs().clamp(
                                0.0,
                                1.0,
                              );
                              return Opacity(
                                opacity: _reduceMotion ? 1 : 1 - distance * .35,
                                alwaysIncludeSemantics: true,
                                child: Transform.translate(
                                  offset: Offset(
                                    0,
                                    _reduceMotion ? 0 : distance * 10,
                                  ),
                                  child: child,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const ScreenInsets.fromLTRB(24, 4, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          label: l.onboardingStep(_index + 1),
                          liveRegion: true,
                          child: ExcludeSemantics(
                            child: SizedBox(
                              height: 28,
                              child: AnimatedBuilder(
                                animation: _pages,
                                builder: (_, _) => Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(4, (index) {
                                    final active =
                                        1 -
                                        (_position - index).abs().clamp(
                                          0.0,
                                          1.0,
                                        );
                                    return Container(
                                      key: ValueKey('onboarding-dot-$index'),
                                      width: 8 + 14 * active,
                                      height: 8,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Color.lerp(
                                          const Color(0xFFCFDEF4),
                                          AppTheme.blue,
                                          active,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (_saveFailed)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              l.onboardingSaveError,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: OnboardingScreen.ink,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        FilledButton(
                          key: const ValueKey('onboarding-primary'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 52),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                          ),
                          onPressed: _moving || _saving ? null : _advance,
                          child: _saving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _index == 3
                                            ? l.onboardingStart
                                            : l.onboardingNext,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      _index == 3
                                          ? AppIcons.confirmed
                                          : AppIcons.forward,
                                      size: 22,
                                    ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeWordmark extends StatelessWidget {
  const _WelcomeWordmark();
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Geonity, by ibercivis',
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            const TextSpan(
              children: [
                TextSpan(text: 'Ge'),
                TextSpan(
                  text: 'o',
                  style: TextStyle(color: AppTheme.blue),
                ),
                TextSpan(text: 'nity'),
              ],
            ),
            style: const TextStyle(
              fontSize: 29,
              height: 1.05,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: OnboardingScreen.ink,
            ),
          ),
          const Text(
            'by ibercivis',
            style: TextStyle(fontSize: 12, color: OnboardingScreen.ink),
          ),
        ],
      ),
    ),
  );
}
