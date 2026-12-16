import 'package:geonity/services/ibercivis_account.dart';

/// An offer as the API sends it, its text in English.
const linkOfferJson = {
  'link_ticket': 'one-answer',
  'email': 'veteran@geonity.invalid',
  'wording': {
    'version': 'the-version-shown',
    'title': 'Link your Geonity account?',
    'body': 'A Geonity account already uses veteran@geonity.invalid.',
    'terms': "By linking, you accept Geonity's terms of use and privacy policy:",
    'decline_note': 'If you decline, nothing changes.',
    'accept': 'Link my account',
    'decline': 'No, thanks',
  },
};

final linkOffer = IbercivisAccountLinkOffer.fromJson(linkOfferJson);
