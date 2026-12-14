import 'package:flutter/material.dart';

/// Scoped to project detail and observation capture; other screens keep their theme.
abstract final class ObservationSurfaces {
  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF111827)
      : const Color(0xFFF5F6F8);
  static BoxDecoration card(BuildContext context) => BoxDecoration(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: .035),
        blurRadius: 18,
        offset: const Offset(0, 4),
      ),
    ],
  );
}
