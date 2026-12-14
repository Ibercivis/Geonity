import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// A back control that stays legible over user-provided cover images.
class SurfaceBackButton extends StatelessWidget {
  const SurfaceBackButton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const ScreenInsets.all(8),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      shape: const CircleBorder(),
      child: BackButton(color: Theme.of(context).colorScheme.onSurface),
    ),
  );
}

/// The dark brand bar used by the React navigation, with mobile safe insets.
class BrandHeader extends StatelessWidget {
  final List<Widget> actions;
  const BrandHeader({super.key, this.actions = const []});

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: ColoredBox(
      color: AppTheme.brandDark,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const ScreenInsets.symmetric(horizontal: 16, vertical: 4),
          child: IconTheme(
            data: const IconThemeData(color: Colors.white, size: 24),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('Icon-geonity.png', width: 32, height: 32),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Geonity',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Mobile counterpart of React's PageHero; grows with translated/scaled text.
class PageHero extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? child;
  final Widget? action;
  const PageHero({
    super.key,
    required this.title,
    this.subtitle,
    this.child,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const ScreenInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                  theme.scaffoldBackgroundColor,
                ]
              : const [Color(0xFFF0F9FF), Color(0xFFEFF6FF), Colors.white],
        ),
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.headlineMedium),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
          if (child != null) ...[const SizedBox(height: 20), child!],
        ],
      ),
    );
  }
}
