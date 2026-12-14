import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/theme/app_theme.dart';

void main() {
  for (final dark in [false, true]) {
    testWidgets(
      'neutral field has contrast and distinct keyboard focus, dark=$dark',
      (tester) async {
        final theme = dark ? AppTheme.dark : AppTheme.light;
        final focus = FocusNode();
        addTearDown(focus.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(24),
                child: TextFormField(
                  focusNode: focus,
                  decoration: const InputDecoration(
                    labelText: 'Synthetic field',
                  ),
                ),
              ),
            ),
          ),
        );
        final field = tester.widget<InputDecorator>(
          find.byType(InputDecorator),
        );
        final rest = field.decoration.enabledBorder!.borderSide.color;
        final luminance = [
          rest.computeLuminance(),
          theme.colorScheme.surface.computeLuminance(),
        ]..sort();
        expect(
          (luminance[1] + .05) / (luminance[0] + .05),
          greaterThanOrEqualTo(3),
        );
        final channels = [rest.r, rest.g, rest.b]..sort();
        expect(channels.last - channels.first, lessThan(.06));
        expect(field.isFocused, false);
        focus.requestFocus();
        await tester.pumpAndSettle();
        final focused = tester.widget<InputDecorator>(
          find.byType(InputDecorator),
        );
        expect(focused.isFocused, true);
        expect(focused.decoration.focusedBorder!.borderSide.color, isNot(rest));
        expect(
          focused.decoration.focusedBorder!.borderSide.width,
          greaterThan(focused.decoration.enabledBorder!.borderSide.width),
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
