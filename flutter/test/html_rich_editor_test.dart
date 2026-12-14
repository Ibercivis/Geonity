import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/widgets/html_rich_editor.dart';

class _CountingEditor extends HtmlRichEditor {
  const _CountingEditor({super.key, super.initialValue, super.onChanged});
  @override
  HtmlRichEditorState createState() => _CountingState();
}

class _CountingState extends HtmlRichEditorState {
  int conversions = 0;
  @override
  String getHtml() {
    conversions++;
    return super.getHtml();
  }
}

void main() {
  testWidgets(
    'selection skips HTML conversion; edits, formatting and history notify',
    (tester) async {
      final key = GlobalKey<_CountingState>();
      final values = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [FlutterQuillLocalizations.delegate],
          home: Scaffold(
            body: SingleChildScrollView(
              child: _CountingEditor(
                key: key,
                initialValue:
                    '<p>Original <strong>formatted</strong> description.</p>',
                onChanged: values.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final controller = tester
          .widget<QuillEditor>(find.byType(QuillEditor))
          .controller;
      final initial = key.currentState!.getHtml();
      final before = key.currentState!.conversions;
      for (var i = 0; i < 30; i++) {
        controller.updateSelection(
          TextSelection.collapsed(offset: 1 + i % 20),
          ChangeSource.local,
        );
      }
      await tester.pump();
      expect(key.currentState!.conversions, before);
      expect(values, isEmpty);
      expect(key.currentState!.getHtml(), initial);

      controller.replaceText(
        0,
        0,
        'Added ',
        const TextSelection.collapsed(offset: 6),
      );
      // Saving can read current HTML immediately, before stream delivery.
      expect(key.currentState!.getHtml(), contains('Added Original'));
      await tester.pump();
      expect(values.last, key.currentState!.getHtml());
      expect(values.last, contains('<strong>formatted</strong>'));
      controller.formatText(0, 5, Attribute.italic);
      await tester.pump();
      expect(values.last, contains('<em>Added</em>'));
      final formatted = values.last;
      controller.undo();
      await tester.pump();
      expect(values.last, isNot(formatted));
      controller.redo();
      await tester.pump();
      expect(values.last, formatted);
      expect(values.last, contains('<strong>formatted</strong>'));
      expect(tester.takeException(), isNull);

      // Dispose with a queued document event: no callback may target its owner.
      controller.replaceText(
        0,
        0,
        'Pending ',
        const TextSelection.collapsed(offset: 0),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      final callbacks = values.length;
      await tester.pump();
      expect(values.length, callbacks);
      expect(tester.takeException(), isNull);
    },
  );
}
