import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/theme/app_icons.dart';
import 'package:geonity/theme/app_theme.dart';
import 'package:geonity/widgets/mobile_navigation.dart';

Future<Uint8List> rasterize(IconData icon) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontSize: 32,
        color: Colors.black,
      ),
    ),
  )..layout();
  painter.paint(canvas, const Offset(4, 4));
  final picture = recorder.endRecording();
  final image = await picture.toImage(48, 48);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  final result = Uint8List.fromList(bytes!.buffer.asUint8List());
  painter.dispose();
  image.dispose();
  picture.dispose();
  return result;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled regular/fill fonts render distinct real glyphs', () async {
    for (final style in ['Regular', 'Fill']) {
      final path = style == 'Regular' ? 'Phosphor.ttf' : 'Phosphor-Fill.ttf';
      final bytes = await rootBundle.load(
        'packages/phosphor_icons/lib/fonts/$path',
      );
      expect(bytes.lengthInBytes, greaterThan(1000));
      await (FontLoader(
        'packages/phosphor_icons/Phosphor$style',
      )..addFont(Future.value(bytes))).load();
    }
    final house = await rasterize(AppIcons.home);
    final observation = await rasterize(AppIcons.observations);
    final selected = await rasterize(AppIcons.homeSelected);
    expect(house.where((byte) => byte != 0), isNotEmpty);
    expect(observation, isNot(orderedEquals(house)));
    expect(selected, isNot(orderedEquals(house)));
  });

  testWidgets(
    'all three navigation states use regular/fill without changing destinations',
    (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StatefulBuilder(
            builder: (_, update) => Scaffold(
              bottomNavigationBar: MobileNavigationBar(
                selectedIndex: selected,
                onSelected: (value) => update(() => selected = value),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      const regular = [AppIcons.home, AppIcons.search, AppIcons.space];
      const filled = [
        AppIcons.homeSelected,
        AppIcons.searchSelected,
        AppIcons.spaceSelected,
      ];
      for (var index = 0; index < 3; index++) {
        final bar = tester.widget<BottomNavigationBar>(
          find.byType(BottomNavigationBar),
        );
        expect((bar.items[index].icon as Icon).icon, regular[index]);
        expect((bar.items[index].activeIcon as Icon).icon, filled[index]);
        await tester.tap(
          find.text(['Inicio', 'Explorar', 'Mi espacio'][index]),
        );
        await tester.pumpAndSettle();
        expect(selected, index);
        expect(tester.takeException(), isNull);
      }
    },
  );
}
