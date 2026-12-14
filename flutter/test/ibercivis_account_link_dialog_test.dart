import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/l10n/app_localizations.dart';
import 'package:geonity/services/ibercivis_account.dart';
import 'package:geonity/widgets/ibercivis_account_link_dialog.dart';

const offer = IbercivisAccountLinkOffer(
  linkTicket: 'one-answer',
  email: 'ana@example.org',
);

/// Opens the dialog from a button and keeps what it answered.
Future<List<bool>> openDialog(WidgetTester tester) async {
  final answers = <bool>[];
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              answers.add(await showIbercivisAccountLinkDialog(context, offer)),
          child: const Text('sign in'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('sign in'));
  await tester.pumpAndSettle();
  return answers;
}

void main() {
  testWidgets('names the account and the terms before linking it', (tester) async {
    await openDialog(tester);

    expect(find.textContaining('ana@example.org'), findsOneWidget);
    expect(find.textContaining('Terms of Use'), findsOneWidget);
  });

  testWidgets('links only on accept', (tester) async {
    final answers = await openDialog(tester);

    await tester.tap(find.text('Link my account'));
    await tester.pumpAndSettle();

    expect(answers, [true]);
  });

  testWidgets('declining does not link', (tester) async {
    final answers = await openDialog(tester);

    await tester.tap(find.text('No, thanks'));
    await tester.pumpAndSettle();

    expect(answers, [false]);
  });

  testWidgets('leaving the dialog does not link', (tester) async {
    final answers = await openDialog(tester);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(answers, [false]);
  });
}
