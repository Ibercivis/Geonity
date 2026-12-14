import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/project_links.dart';
import 'home_screen.dart';
import 'project_detail_screen.dart';

/// Resumes a project after the existing login/consent flow, above the normal Home.
class ProjectLinkResumeScreen extends StatefulWidget {
  const ProjectLinkResumeScreen({super.key});

  @override
  State<ProjectLinkResumeScreen> createState() =>
      _ProjectLinkResumeScreenState();
}

class _ProjectLinkResumeScreenState extends State<ProjectLinkResumeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resume());
  }

  Future<void> _resume() async {
    if (!await AuthService().isLoggedIn()) return;
    final id = await ProjectLinks.takePending();
    if (!mounted || id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        settings: RouteSettings(name: '/projects/$id'),
        builder: (_) => ProjectDetailScreen(projectId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => const HomeScreen();
}
