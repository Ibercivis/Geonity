import 'package:flutter/material.dart';
import 'project_workspace_screen.dart';

/// Stable route used by Mi espacio and the project detail management menu.
class CreateProjectScreen extends StatelessWidget {
  final int? projectId;
  final String? localDraftId;
  const CreateProjectScreen({super.key, this.projectId, this.localDraftId});
  @override
  Widget build(BuildContext context) =>
      ProjectWorkspaceScreen(projectId: projectId, localDraftId: localDraftId);
}
