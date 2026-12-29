// Every request to the API names the app and its installed version in
// `X-Citsci-App`, as `<name>/<version>`, with the name and the version of
// pubspec.yaml. Signed in or not.
//
// The API is `package:http`'s MockClient, so these cases run with no backend.
// Two requests are not here: the Google sign-in, which starts in Google's
// plugin, and the download of a project's observations, which its screen sends.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/services/auth_service.dart';
import 'package:geonity/services/category_service.dart';
import 'package:geonity/services/connection_helper.dart';
import 'package:geonity/services/ibercivis_account.dart';
import 'package:geonity/services/invitation_service.dart';
import 'package:geonity/services/observation_service.dart';
import 'package:geonity/services/organization_service.dart';
import 'package:geonity/services/project_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ibercivis_account_link_offer.dart';
import 'installed_version.dart';

void main() {
  final pubspec = readPubspec();
  final header = '${pubspec.name}/${pubspec.version}';
  final auth = AuthService();
  final categories = CategoryService();
  final invitations = InvitationService();
  final observations = ObservationService();
  final organizations = OrganizationService();
  final projects = ProjectService();
  late List<http.Request> sent;

  setUp(() {
    installAsInPubspec();
    sent = [];
  });

  http.Response answer(http.Request request) => request.url.path == '/api/users/auth/ibercivis/'
      ? http.Response(jsonEncode(linkOfferJson), 202)
      : http.Response(jsonEncode({'key': 'new-token'}), 200);

  /// Runs [call], and checks that it sent at least one request and that each
  /// one had the header. What the call makes of the answer does not matter here.
  Future<void> expectHeaderOnEveryRequest(Future<Object?> Function() call) async {
    final client = MockClient((request) async {
      sent.add(request);
      return answer(request);
    });
    try {
      await http.runWithClient(call, () => client);
    } catch (_) {}

    expect(sent, isNotEmpty);
    for (final request in sent) {
      expect(
        request.headers['X-Citsci-App'],
        header,
        reason: '${request.method} ${request.url.path}',
      );
    }
  }

  void each(Map<String, Future<Object?> Function()> calls) => calls.forEach(
        (name, call) => test(name, () => expectHeaderOnEveryRequest(call)),
      );

  group('signed out', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    each({
      'the ways in': auth.signInOptions,
      'password sign-in': () => auth.login('chiara@geonity.invalid', 'a-password'),
      'sign-up': () => auth.register('chiara@geonity.invalid', 'a-password', 'a-password'),
      'password reset': () => auth.requestPasswordReset('chiara@geonity.invalid'),
      'Ibercivis account sign-in, and linking the account': () => auth.redeemIbercivisAccountCode(
            const IbercivisAccountCode(
              code: 'an-authorization-code',
              codeVerifier: 'the-verifier',
              redirectUri: 'es.ibercivis.geonity:/oauth2redirect',
            ),
            confirmLink: (_) async => true,
          ),
      'whether the server answers': ConnectionHelper.isServerReachable,
    });
  });

  group('signed in', () {
    setUp(() => SharedPreferences.setMockInitialValues({AuthService.keyStorageKey: 'old-token'}));

    each({
      'sign-out': auth.logout,
      'consent': auth.submitConsent,
      'deleting the account': auth.deleteAccount,
      'who am I': auth.getUserInfo,
      'the profile': auth.getUserProfile,
      'changing the profile': () => auth.updateProfile(firstName: 'Chiara', lastName: 'B'),
      'the categories': categories.getCategories,
      'the invitations': invitations.getPendingInvitations,
      'accepting an invitation': () => invitations.acceptInvitation(1),
      'rejecting an invitation': () => invitations.rejectInvitation(1),
      'the observations': () => observations.getObservations(1),
      'my observations': observations.getMyObservations,
      "an observation's project": () => observations.getProject(1),
      'the hexagons of the map': () => observations.getHexObservations(1),
      "a project's form": () => observations.getFieldFormIdFromProject(1),
      'deleting an observation': () => observations.deleteObservation(1),
      'the questions': () => observations.getFieldFormQuestions(1),
      'the observations of the map': () => observations.getMapObservations(1),
      'my observations of a form': () => observations.getMyObservationsForFieldForm(1),
      'an observation': () => observations.getObservationDetail(1),
      'uploading an observation': () => observations.createObservation(
            fieldFormId: 1,
            latitude: 41.6,
            longitude: -0.9,
            data: {'1': 'a'},
          ),
      'the organisations': organizations.getOrganizations,
      'the types of organisation': organizations.getOrganizationTypes,
      'an organisation, as stored': () => organizations.getOrganizationDetailRaw(1),
      'creating an organisation': () => organizations.createOrganization(principalName: 'A'),
      'changing an organisation': () =>
          organizations.updateOrganization(organizationId: 1, principalName: 'A'),
      'my organisations': organizations.getMyOrganizations,
      'an organisation': () => organizations.getOrganizationDetail(1),
      'inviting to an organisation': () => organizations.inviteToOrganization(
            organizationId: 1,
            email: 'someone@geonity.invalid',
            role: 'member',
          ),
      'leaving an organisation': () => organizations.leaveOrganization(1),
      'deleting an organisation': () => organizations.deleteOrganization(1),
      "an organisation's invitations": () => organizations.getOrganizationInvitations(1),
      'my invitations to organisations': organizations.getPendingOrganizationInvitations,
      'joining an organisation': () => organizations.acceptOrganizationInvitation(1),
      'refusing an organisation': () => organizations.rejectOrganizationInvitation(1),
      'the projects': projects.getProjects,
      'my projects': projects.getMyProjects,
      'the projects I manage': projects.getMyAdminProjects,
      'the projects I take part in': projects.getMyParticipatingProjects,
      'the projects I like': projects.getMyLikedProjects,
      'the drafts': projects.getDraftProjects,
      'liking a project': () => projects.toggleLike(1),
      'a project': () => projects.getProjectDetail(1),
      'a form': () => projects.getFieldForm(1),
      "an organisation's projects": () => projects.getProjectsByOrganization(1),
      "a project's password": () => projects.validatePassword(1, 'a-password'),
      'deleting a project': () => projects.deleteProject(1),
      'the topics': projects.getTopics,
      'the countries': projects.getCountries,
      'the types of question': projects.getQuestionTypes,
      'creating a project': () => projects.createProject(name: 'A', description: 'B'),
      'changing a project': () =>
          projects.updateProject(projectId: 1, name: 'A', description: 'B'),
      'inviting an administrator': () => projects.inviteAdmin(1, 'someone@geonity.invalid'),
      "a project's invitations": () => projects.getProjectInvitations(1),
      'the organisations to choose from': projects.getOrganizations,
      "changing a project's organisations": () => projects.updateProjectOrganizations(1, [2]),
    });
  });
}
