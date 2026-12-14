import '../theme/app_icons.dart';
import '../widgets/organization_content.dart';
import '../models/organization.dart';
import '../utils/multilingual_utils.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/project.dart';
import '../services/organization_service.dart';
import '../services/project_service.dart';
import '../services/auth_service.dart';
import 'create_organization_screen.dart';
import 'manage_organization_admins_screen.dart';

class OrganizationDetailScreen extends StatefulWidget {
  final int organizationId;
  final OrganizationService? organizationService;
  final ProjectService? projectService;
  final Future<int?> Function()? userIdProvider;

  const OrganizationDetailScreen({
    super.key,
    required this.organizationId,
    this.organizationService,
    this.projectService,
    this.userIdProvider,
  });

  @override
  State<OrganizationDetailScreen> createState() =>
      _OrganizationDetailScreenState();
}

class _OrganizationDetailScreenState extends State<OrganizationDetailScreen> {
  late final _organizationService =
      widget.organizationService ?? OrganizationService();
  late final _projectService = widget.projectService ?? ProjectService();
  final _authService = AuthService();
  Map<String, dynamic>? _orgData;
  List<Project> _projects = [];
  bool _isLoading = true;
  int? _userId;
  Map<int, String> _types = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadOrganizationData();
  }

  Future<void> _loadOrganizationData() async {
    setState(() => _isLoading = true);
    try {
      final results = await Future.wait([
        widget.userIdProvider?.call() ?? _authService.getUserId(),
        _organizationService.getOrganizationDetail(widget.organizationId),
        _projectService.getProjectsByOrganization(
          widget.organizationId,
          throwOnError: true,
        ),
        _organizationService.getOrganizationTypes(),
      ]);
      final userId = results[0] as int?;
      final orgDetail = results[1] as Map<String, dynamic>?;
      final projects = results[2] as List<Project>;

      if (!mounted) return;
      setState(() {
        _types = {
          for (final row in results[3] as List<Map<String, dynamic>>)
            if (row['id'] is int)
              row['id'] as int: localizedText(row['type'] ?? row['name']),
        };
        _userId = userId;
        _orgData = orgDetail;
        _projects = projects;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading organization data: $e');
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  void _showLeaveOrganizationDialog() {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.organizationLeaveConfirmTitle),
        content: Text(l10n.organizationLeaveConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(
                context,
              ); // Usar context del widget, no del diálogo
              final navigator = Navigator.of(context);

              Navigator.pop(dialogContext); // Cerrar diálogo
              final success = await _organizationService.leaveOrganization(
                widget.organizationId,
              );
              if (!mounted) return;

              if (success) {
                final msg = AppLocalizations.of(context)!.organizationLeft;
                navigator.pop(true); // Volver a la pantalla anterior
                messenger.showSnackBar(SnackBar(content: Text(msg)));
              } else {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(context)!.organizationLeaveError,
                    ),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.leave),
          ),
        ],
      ),
    );
  }

  void _showInviteDialog() {
    final emailController = TextEditingController();
    String selectedRole = 'member';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.inviteMember),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.emailFieldLabel,
                  hintText: AppLocalizations.of(context)!.inviteMemberHint,
                  border: const OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                icon: const Icon(AppIcons.expand),
                value: selectedRole,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.roleLabel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: 'member',
                    child: Text(AppLocalizations.of(context)!.roleMember),
                  ),
                  DropdownMenuItem(
                    value: 'administrator',
                    child: Text(
                      AppLocalizations.of(context)!.roleAdministrator,
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedRole = value);
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final email = emailController.text.trim();
                if (email.isEmpty || !email.contains('@')) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppLocalizations.of(context)!.enterValidEmail,
                      ),
                    ),
                  );
                  return;
                }

                Navigator.pop(context);

                final result = await _organizationService.inviteToOrganization(
                  organizationId: widget.organizationId,
                  email: email,
                  role: selectedRole,
                );

                if (mounted) {
                  final localizations = AppLocalizations.of(context)!;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        result['success']
                            ? localizations.invitationSent
                            : (result['error'] ?? localizations.inviteMember),
                      ),
                      backgroundColor: result['success'] ? null : Colors.red,
                    ),
                  );

                  if (result['success']) {
                    _loadOrganizationData(); // Recargar datos
                  }
                }
              },
              child: Text(AppLocalizations.of(context)!.sendInvitation),
            ),
          ],
        ),
      ),
    ).then((_) => emailController.dispose());
  }

  int? _id(dynamic value) => value is int
      ? value
      : value is Map && value['id'] is int
      ? value['id'] as int
      : null;
  Set<int> _ids(dynamic value) =>
      value is List ? value.map(_id).whereType<int>().toSet() : {};
  String? get _role {
    final data = _orgData;
    if (data == null || _userId == null) return null;
    final creator = data['is_creator'] is bool
        ? data['is_creator'] == true
        : _id(data['creator']) == _userId;
    final admin = data['is_admin'] is bool
        ? data['is_admin'] == true
        : _ids(data['administrators']).contains(_userId);
    final member = data['is_member'] is bool
        ? data['is_member'] == true
        : _ids(data['members']).contains(_userId);
    return creator
        ? 'creator'
        : admin
        ? 'administrator'
        : member
        ? 'member'
        : null;
  }

  Future<void> _edit() async {
    if (!['creator', 'administrator'].contains(_role)) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CreateOrganizationScreen(organizationId: widget.organizationId),
      ),
    );
    if (mounted && result == true) _loadOrganizationData();
  }

  Future<void> _manage() async {
    if (!['creator', 'administrator'].contains(_role)) return;
    final l = AppLocalizations.of(context)!;
    final creatorId = _id(_orgData?['creator']);
    final admins = _orgData?['administrators'];
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ManageOrganizationAdminsScreen(
          organizationId: widget.organizationId,
          creator: creatorId == null
              ? null
              : {'id': creatorId, 'username': l.creator},
          administrators: admins is! List
              ? null
              : [
                  for (final admin in admins)
                    if (_id(admin) != null)
                      {
                        'id': _id(admin),
                        'username': admin is Map
                            ? (admin['name'] ??
                                  admin['username'] ??
                                  l.roleAdministrator)
                            : l.roleAdministrator,
                      },
                ],
        ),
      ),
    );
    if (mounted && result == true) _loadOrganizationData();
  }

  Future<void> _delete() async {
    if (_role != 'creator' || _busy) return;
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteOrganizationQuestion),
        content: Text(l.deleteOrganizationConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    final success = await _organizationService.deleteOrganization(
      widget.organizationId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? l.organizationDeleted : l.organizationDeleteError,
        ),
      ),
    );
    if (success) Navigator.pop(context, true);
  }

  Future<void> _options() async {
    if (_busy || _role == null) return;
    final l = AppLocalizations.of(context)!;
    final admin = ['creator', 'administrator'].contains(_role);
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (admin) ...[
              ListTile(
                leading: const Icon(AppIcons.edit),
                title: Text(l.editOrganizationTitle),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
              ListTile(
                leading: const Icon(AppIcons.admin),
                title: Text(l.adminAndInvitationsTitle),
                onTap: () => Navigator.pop(context, 'manage'),
              ),
              ListTile(
                leading: const Icon(AppIcons.inviteUsers),
                title: Text(l.inviteMember),
                onTap: () => Navigator.pop(context, 'invite'),
              ),
            ],
            if (_role != 'creator')
              ListTile(
                leading: const Icon(AppIcons.logout),
                title: Text(l.leave),
                onTap: () => Navigator.pop(context, 'leave'),
              ),
            if (_role == 'creator')
              ListTile(
                leading: const Icon(AppIcons.delete),
                title: Text(l.delete),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (action) {
      case 'edit':
        await _edit();
      case 'manage':
        await _manage();
      case 'invite':
        _showInviteDialog();
      case 'leave':
        _showLeaveOrganizationDialog();
      case 'delete':
        await _delete();
    }
  }

  Future<void> _openLink(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.error)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_isLoading)
      return Scaffold(
        appBar: AppBar(title: Text(l.navOrganizations)),
        body: const Center(child: CircularProgressIndicator()),
      );
    if (_orgData == null)
      return Scaffold(
        appBar: AppBar(title: Text(l.navOrganizations)),
        body: Center(
          child: TextButton(
            onPressed: _loadOrganizationData,
            child: Text(l.retry),
          ),
        ),
      );
    final org = Organization.fromJson(_orgData!);
    // Count the server's member list, never infer membership from local roles.
    final memberIds = _ids(_orgData!['members']);
    final role = _role;
    return Scaffold(
      body: Stack(
        children: [
          OrganizationProfileContent(
            organization: org,
            projects: _projects,
            types: org.typeNames.isNotEmpty
                ? org.typeNames.join(' · ')
                : org.typeIds
                      .map((id) => _types[id])
                      .whereType<String>()
                      .join(' · '),
            memberCount: _orgData!['members'] is List ? memberIds.length : null,
            members: {
              for (final row
                  in _orgData!['members'] is List
                      ? _orgData!['members'] as List
                      : const [])
                if (_id(row) case final int id)
                  id:
                      row is Map &&
                          row['name'] is String &&
                          (row['name'] as String).trim().isNotEmpty
                      ? (row['name'] as String).trim()
                      : '#$id',
            },
            role: role == 'creator'
                ? l.organizationRoleCreator
                : role == 'administrator'
                ? l.organizationRoleAdministrator
                : role == 'member'
                ? l.organizationRoleMember
                : null,
            website: _orgData!['url'] as String?,
            email: _orgData!['contactMail'] as String?,
            onBack: () => Navigator.maybePop(context),
            onOptions: role == null || _busy ? null : _options,
            onLink: _openLink,
          ),
          if (_busy)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: LinearProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
