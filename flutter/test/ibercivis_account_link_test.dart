// What the app sends after the API answers a sign-in with a link offer: the
// acceptance only when the person accepts, and nothing more otherwise.
//
// The API is `package:http`'s MockClient, so these cases run with no backend.
// The system browser's half is not exercised; a code is handed in directly.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/ibercivis_account.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const code = IbercivisAccountCode(
  code: 'an-authorization-code',
  codeVerifier: 'the-verifier',
  redirectUri: 'es.ibercivis.geonity:/oauth2redirect',
);

const offer = {'link_ticket': 'one-answer', 'email': 'veteran@geonity.invalid'};

Future<String?> storedKey() async =>
    (await SharedPreferences.getInstance()).getString(AuthService.keyStorageKey);

void main() {
  late List<http.Request> sent;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sent = [];
  });

  /// Redeems [code] against an API that answers each request with [answers], in order.
  Future<String?> redeem(
    List<http.Response> answers, {
    required ConfirmIbercivisAccountLink confirmLink,
  }) {
    final client = MockClient((request) async {
      sent.add(request);
      return answers[sent.length - 1];
    });
    return http.runWithClient(
      () => AuthService().redeemIbercivisAccountCode(code, confirmLink: confirmLink),
      () => client,
    );
  }

  test('accepting the offer links the account and signs in', () async {
    IbercivisAccountLinkOffer? shown;

    final error = await redeem(
      [http.Response(jsonEncode(offer), 202), http.Response(jsonEncode({'key': 'the-key'}), 200)],
      confirmLink: (o) async {
        shown = o;
        return true;
      },
    );

    expect(error, isNull);
    expect(shown!.email, 'veteran@geonity.invalid');
    expect(sent.last.url.path, '/api/users/auth/ibercivis/link/');
    expect(jsonDecode(sent.last.body), {
      'link_ticket': 'one-answer',
      'wording': ibercivisAccountLinkWording,
    });
    expect(await storedKey(), 'the-key');
  });

  test('declining posts nothing more and signs nobody in', () async {
    final error = await redeem(
      [http.Response(jsonEncode(offer), 202)],
      confirmLink: (_) async => false,
    );

    expect(error, isNotNull);
    expect(sent, hasLength(1));
    expect(await storedKey(), isNull);
  });

  test('a refused acceptance signs nobody in', () async {
    final error = await redeem(
      [
        http.Response(jsonEncode(offer), 202),
        http.Response(jsonEncode({'wording': ['Incorrect value']}), 400),
      ],
      confirmLink: (_) async => true,
    );

    expect(error, isNotNull);
    expect(await storedKey(), isNull);
  });

  test('without an offer nobody is asked', () async {
    var asked = false;

    final error = await redeem(
      [http.Response(jsonEncode({'email': ['in use']}), 400)],
      confirmLink: (_) async => asked = true,
    );

    expect(error, contains('Ya hay una cuenta de Geonity'));
    expect(asked, isFalse);
  });
}
