import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../l10n/app_localizations.dart';
import '../config/community.dart';
import '../services/auth_service.dart';
import '../services/locale_service.dart';
import '../services/observation_service.dart';
import '../services/theme_service.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'changelog_screen.dart';
import 'home_screen.dart';
import '../widgets/own_profile_content.dart';
import '../widgets/project_editor_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _observationService = ObservationService();
  Map<String, dynamic>? _profileData;
  int? _observationCount;
  int? _createdCount;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<int?> _loadObservationCount() async {
    try {
      return (await _observationService.getMyObservationPage()).count;
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final results = await Future.wait<dynamic>([
      _authService.getUserProfile(),
      _loadObservationCount(),
    ]);
    if (!mounted) return;
    setState(() {
      _profileData = results[0] as Map<String, dynamic>?;
      _observationCount = results[1] as int?;
      final created = _profileData?['created_projects'];
      _createdCount = created is List
          ? created
                .whereType<Map>()
                .map((p) => p['id'])
                .whereType<int>()
                .toSet()
                .length
          : null;
      _isLoading = false;
    });
  }

  Future<void> _openCommunity() async {
    final uri = communityUri(
      Localizations.localeOf(context).languageCode,
      Theme.of(context).platform,
    );
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (error) {
      debugPrint('Could not open Telegram: $error');
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.telegramCommunityError),
      ),
    );
  }

  void _showSettingsSheet() {
    final l = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .85,
          ),
          child: SingleChildScrollView(
            padding: const ScreenInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l.uxAccountSettings,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                if (cleanProfileText(_profileData?['email']).isNotEmpty)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(AppIcons.email),
                    title: Text(cleanProfileText(_profileData?['email'])),
                  ),
                Consumer<LocaleService>(
                  builder: (ctx, locale, _) => DropdownButtonFormField<String>(
                    initialValue: locale.getCurrentLanguage(),
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.languageTitle),
                    items: [
                      DropdownMenuItem(
                        value: 'system',
                        child: Text(l.languageSystem),
                      ),
                      DropdownMenuItem(
                        value: 'es',
                        child: Text(l.languageSpanish),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text(l.languageEnglish),
                      ),
                      DropdownMenuItem(
                        value: 'pt',
                        child: Text(l.languagePortuguese),
                      ),
                      DropdownMenuItem(
                        value: 'it',
                        child: Text(l.languageItalian),
                      ),
                    ],
                    onChanged: (v) =>
                        locale.setLocale(v == 'system' ? null : v),
                  ),
                ),
                const SizedBox(height: 16),
                Consumer<ThemeService>(
                  builder: (ctx, theme, _) => DropdownButtonFormField<String>(
                    initialValue: theme.getCurrentThemeMode(),
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l.themeTitle),
                    items: [
                      DropdownMenuItem(
                        value: 'system',
                        child: Text(l.themeSystem),
                      ),
                      DropdownMenuItem(
                        value: 'light',
                        child: Text(l.themeLight),
                      ),
                      DropdownMenuItem(value: 'dark', child: Text(l.themeDark)),
                    ],
                    onChanged: (v) {
                      if (v != null) theme.setThemeMode(v);
                    },
                  ),
                ),
                const SizedBox(height: 16),
                FutureBuilder<PackageInfo>(
                  future: PackageInfo.fromPlatform(),
                  builder: (ctx, snap) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(AppIcons.info),
                    title: Text(l.appVersion),
                    subtitle: Text(
                      snap.hasData
                          ? '${snap.data!.version} (${snap.data!.buildNumber})'
                          : '—',
                    ),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.newFeatures),
                  title: Text(l.whatsNew),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const ChangelogScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.privacy),
                  title: Text(l.privacyPolicy),
                  trailing: const Icon(AppIcons.externalLink),
                  onTap: () => launchUrl(
                    Uri.parse('https://geonity.ibercivis.es/privacy-policy'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(AppIcons.logout),
                  title: Text(l.logout),
                  onTap: () {
                    Navigator.pop(ctx);
                    _logout();
                  },
                ),
                const Divider(height: 24),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    AppIcons.delete,
                    color: Theme.of(ctx).colorScheme.error,
                  ),
                  title: Text(l.deleteAccount),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showDeleteAccountDialog();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.deleteAccountWeb),
                  trailing: const Icon(AppIcons.externalLink),
                  onTap: () => launchUrl(
                    Uri.parse('https://geonity.ibercivis.es/delete-account'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _showDeleteAccountDialog() async {
    bool keepObservations = true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(ctx)!.deleteAccountTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppLocalizations.of(ctx)!.deleteAccountMessage),
              const SizedBox(height: 16),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  AppLocalizations.of(ctx)!.deleteAccountKeepObservations,
                ),
                subtitle: Text(
                  AppLocalizations.of(ctx)!.deleteAccountObservationsWarning,
                  style: const TextStyle(fontSize: 12),
                ),
                value: keepObservations,
                onChanged: (value) =>
                    setDialogState(() => keepObservations = value ?? true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(ctx)!.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                AppLocalizations.of(ctx)!.delete,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !mounted) return;

    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      await _authService.deleteAccount(keepObservations: keepObservations);
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      debugPrint('Error deleting account: $e');
      messenger.showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.deleteAccountError),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (_isLoading)
      return Scaffold(
        appBar: ProjectEditorAppBar(title: l.myProfile),
        body: const Center(child: CircularProgressIndicator()),
      );
    if (_profileData == null)
      return Scaffold(
        appBar: ProjectEditorAppBar(title: l.myProfile),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.errorLoadingProfile),
              TextButton(onPressed: _loadProfile, child: Text(l.retry)),
            ],
          ),
        ),
      );
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: OwnProfileContent(
          data: _profileData!,
          observations: _observationCount,
          createdProjects: _createdCount,
          onBack: () => Navigator.maybePop(context),
          onSettings: _showSettingsSheet,
          onCommunity: _openCommunity,
          onSpace: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => const HomeScreen(initialSection: 2),
            ),
            (_) => false,
          ),
          onEdit: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute<bool>(
                builder: (_) => EditProfileScreen(profileData: _profileData!),
              ),
            );
            if (result == true && mounted) _loadProfile();
          },
        ),
      ),
    );
  }
}
