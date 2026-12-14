import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_icons.dart';

/// Shared with react/src/index.css. Keep brand and neutral colors explicit so
/// Material's generated palette doesn't introduce purple-tinted surfaces.
abstract final class AppTheme {
  static const brandDark = Color(0xFF111827);
  static const blue = Color(0xFF2463EB);
  static const radius = 12.0;

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final foreground = dark ? const Color(0xFFF9FAFB) : brandDark;
    final surface = dark ? const Color(0xFF171F30) : Colors.white;
    final muted = dark ? const Color(0xFF212C3B) : const Color(0xFFF1F2F4);
    final border = dark ? const Color(0xFF253247) : const Color(0xFFE5E7EB);
    final secondaryText = dark
        ? const Color(0xFF9CA3AF)
        : const Color(0xFF6B7280);
    // Same neutral field outline as React --input; blue remains focus/selection.
    final fieldOutline = dark
        ? const Color(0xFF979AA1)
        : const Color(0xFF898D94);
    final primary = dark ? const Color(0xFF3B76ED) : blue;
    final scheme = ColorScheme.fromSeed(seedColor: blue, brightness: brightness)
        .copyWith(
          primary: primary,
          onPrimary: Colors.white,
          primaryContainer: dark
              ? const Color(0xFF102958)
              : const Color(0xFFE8F0FE),
          onPrimaryContainer: dark
              ? const Color(0xFF9DBCFA)
              : const Color(0xFF1746BA),
          secondary: primary,
          onSecondary: Colors.white,
          secondaryContainer: muted,
          onSecondaryContainer: foreground,
          tertiary: const Color(0xFF1BAF7A),
          surface: surface,
          onSurface: foreground,
          onSurfaceVariant: secondaryText,
          surfaceContainerLowest: dark ? brandDark : Colors.white,
          surfaceContainerLow: surface,
          surfaceContainer: muted,
          surfaceContainerHigh: muted,
          surfaceContainerHighest: muted,
          outline: fieldOutline,
          outlineVariant: border,
          error: dark ? const Color(0xFFED2F7B) : const Color(0xFFEB1470),
          onError: Colors.white,
          surfaceTint: Colors.transparent,
        );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    final inputShape = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: fieldOutline),
    );
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );
    return base.copyWith(
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.back),
        closeButtonIconBuilder: (_) => const Icon(AppIcons.close),
        drawerButtonIconBuilder: (_) => const Icon(AppIcons.menu),
        endDrawerButtonIconBuilder: (_) => const Icon(AppIcons.menu),
      ),
      scaffoldBackgroundColor: dark ? brandDark : Colors.white,
      textTheme: base.textTheme.copyWith(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
          color: foreground,
        ),
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: foreground,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: foreground,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
        bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: foreground),
        bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: foreground),
        bodySmall: TextStyle(fontSize: 12, height: 1.4, color: secondaryText),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: brandDark,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: inputShape,
        enabledBorder: inputShape,
        focusedBorder: inputShape.copyWith(
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: inputShape.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        hintStyle: TextStyle(color: secondaryText, fontSize: 14),
        prefixIconColor: secondaryText,
        suffixIconColor: secondaryText,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        shape: shape.copyWith(side: BorderSide(color: border)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: buttonStyle),
      filledButtonTheme: FilledButtonThemeData(style: buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          minimumSize: const Size(48, 48),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: TextStyle(fontSize: 13, color: foreground),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      tabBarTheme: TabBarThemeData(
        labelColor: primary,
        unselectedLabelColor: secondaryText,
        indicatorColor: primary,
        dividerColor: border,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 13),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: primary,
        unselectedItemColor: secondaryText,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: shape,
        elevation: 2,
      ),
    );
  }
}
