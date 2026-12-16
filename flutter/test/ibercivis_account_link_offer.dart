import 'package:geonity/services/ibercivis_account.dart';

/// The 202 body of an offer to link, with English text.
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
