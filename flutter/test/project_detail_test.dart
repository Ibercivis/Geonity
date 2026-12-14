import 'package:flutter_test/flutter_test.dart';
import 'package:geonity/models/project_detail.dart';
import 'package:geonity/services/project_links.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'authentication destination follows nested project details when returning',
    () {
      final outer = Object();
      final inner = Object();
      final repeated = Object();
      addTearDown(() {
        for (final owner in [outer, inner, repeated]) {
          ProjectLinks.unregisterDetail(owner);
        }
      });
      ProjectLinks.registerDetail(outer, 172);
      ProjectLinks.registerDetail(inner, 13);
      expect(ProjectLinks.activeProjectId, 13);
      ProjectLinks.unregisterDetail(inner);
      expect(ProjectLinks.activeProjectId, 172);
      ProjectLinks.registerDetail(repeated, 172);
      ProjectLinks.unregisterDetail(outer);
      expect(ProjectLinks.activeProjectId, 172);
      ProjectLinks.unregisterDetail(repeated);
      expect(ProjectLinks.activeProjectId, isNull);
    },
  );

  ProjectDetail detail(
    Map<String, dynamic> data, {
    bool signedIn = true,
    bool cached = false,
  }) => ProjectDetail(
    id: 220,
    data: data,
    authenticated: signedIn,
    cached: cached,
  );

  test(
    'creator and invited administrator have distinct destructive permissions',
    () {
      final creator = detail({
        'is_creator': true,
        'private_data': true,
        'is_private': true,
      });
      final admin = detail({
        'is_admin': true,
        'private_data': true,
        'is_private': true,
      });
      expect(creator.canDelete, isTrue);
      expect(admin.canDelete, isFalse);
      for (final project in [creator, admin]) {
        expect(project.canManage, isTrue);
        expect(project.canDownloadData, isTrue);
        expect(project.canAccess, isTrue);
      }
      expect(detail({'is_creator': true}, signedIn: false).canDelete, isFalse);
    },
  );

  test(
    'participant exports follow actual privacy settings, not ended status',
    () {
      expect(detail({'ended': true}).canDownloadData, isTrue);
      expect(detail({}, signedIn: false).canDownloadData, isFalse);
      for (final data in [
        {'private_data': true},
        {'fuzzy': true},
        {'is_fuzzy': true},
        {'is_private': true, 'is_member': true},
      ]) {
        expect(detail(data).canDownloadData, isFalse);
      }
      expect(detail({'is_private': true}).canAccess, isFalse);
      expect(detail({'is_private': true, 'is_member': true}).canAccess, isTrue);
    },
  );

  test('cached details do not invent roles, statistics or active status', () {
    final project = detail({
      'is_creator': true,
      'total_likes': 20,
    }, cached: true);
    expect(project.canManage, isFalse);
    expect(project.canDownloadData, isFalse);
    expect(project.count('total_likes'), isNull);
    expect(project.statusKnown, isFalse);
    expect(detail({'ended': true}, cached: true).isFinished, isTrue);
    expect(detail({'creator': 12}).creatorName, isEmpty);
  });

  test(
    'project links validate domain and identifier without trusting query data',
    () {
      expect(
        ProjectLinks.projectUrl(220).toString(),
        'https://geonity.ibercivis.es/projects/220',
      );
      for (final path in [
        '/projects/220',
        '/projects/220/',
        'https://geonity.ibercivis.es/projects/220?source=share',
      ]) {
        expect(ProjectLinks.projectId(path), 220);
      }
      for (final path in [
        'https://example.com/projects/220',
        '//example.com/projects/220',
        'http://geonity.ibercivis.es/projects/220',
        'https://geonity.ibercivis.es:444/projects/220',
        '/projects/0',
        '/projects/-1',
        '/projects/220/edit',
        '/contribute/220',
        '/projects/220#secret',
      ]) {
        expect(ProjectLinks.projectId(path), isNull);
      }
    },
  );

  test(
    'pending destination survives a new preferences instance and is consumed once',
    () async {
      SharedPreferences.setMockInitialValues({});
      await ProjectLinks.remember(220);
      expect(await ProjectLinks.takePending(), 220);
      expect(await ProjectLinks.takePending(), isNull);
    },
  );
}
