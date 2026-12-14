import 'package:flutter/material.dart';

/// A restrained brand surface; content and scroll geometry stay unchanged.
class BrandWash extends StatelessWidget {
  final Widget child;
  final double height;
  final double top;
  final bool enabled;
  const BrandWash({
    super.key,
    required this.child,
    this.height = 300,
    this.top = 0,
    this.enabled = true,
  });
  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final colors = Theme.of(context).colorScheme;
    return Stack(
      children: [
        Positioned.fill(
          top: top,
          left: 0,
          right: 0,
          bottom: 0,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.alphaBlend(
                          colors.primary.withValues(alpha: .18),
                          colors.surface,
                        ),
                        colors.primaryContainer.withValues(alpha: .45),
                        colors.surface.withValues(alpha: 0),
                      ],
                      stops: const [0, .42, 1],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
