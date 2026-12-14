import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../models/project_editor.dart';
import '../services/project_editor_controller.dart';
import '../services/project_editor_service.dart';
import '../theme/app_icons.dart';
import 'brand_wash.dart';

String projectQuestionLabel(AppLocalizations l, String code) => switch (code) {
  'STR' => l.editorText,
  'NUM' => l.editorNumber,
  'DATE' => l.editorDate,
  'IMG' => l.editorImage,
  'AUDIO' => l.editorAudio,
  'CHOICE' => l.editorSingle,
  'MCHOICE' => l.editorMultiple,
  'QR' => l.editorQr,
  _ => code,
};

IconData projectQuestionIcon(String code) => switch (code) {
  'STR' => AppIcons.text,
  'NUM' => AppIcons.number,
  'DATE' => AppIcons.calendar,
  'IMG' => AppIcons.image,
  'AUDIO' => AppIcons.microphone,
  'CHOICE' => AppIcons.form,
  'MCHOICE' => AppIcons.checklist,
  'QR' => AppIcons.qr,
  _ => AppIcons.help,
};

class ProjectEditorNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool warning;
  const ProjectEditorNotice(
    this.text, {
    super.key,
    this.icon = AppIcons.info,
    this.warning = false,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warning ? colors.errorContainer : colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 23,
            color: warning ? colors.onErrorContainer : colors.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: warning
                    ? colors.onErrorContainer
                    : colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProjectEditorTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? tone;
  const ProjectEditorTile({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    this.onTap,
    this.trailing,
    this.tone,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 5,
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: tone?.withValues(alpha: .12) ?? colors.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: tone ?? colors.primary, size: 24),
          ),
          title: Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          subtitle: subtitle == null
              ? null
              : Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: colors.onSurfaceVariant,
                  ),
                ),
          trailing:
              trailing ??
              (onTap == null ? null : const Icon(AppIcons.next, size: 20)),
          onTap: onTap,
        ),
      ),
    );
  }
}

class ProjectEditorSaveStatus extends StatelessWidget {
  final ProjectEditorController controller;
  const ProjectEditorSaveStatus(this.controller, {super.key});
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final text = controller.conflict
        ? l.editorConflict
        : switch (controller.state) {
            ProjectSaveState.changed => l.editorChanged,
            ProjectSaveState.saving => l.editorSaving,
            ProjectSaveState.local => l.editorLocal,
            ProjectSaveState.synced => l.editorSynced,
            ProjectSaveState.error => l.editorError,
          };
    final failure = controller.error;
    final detail = failure is ProjectEditorFailure
        ? switch (failure.message) {
            'permission' || 'authentication' => l.editorNoPermission,
            'structure_locked' =>
              controller.document.structureLocked
                  ? l.editorStructureLocked
                  : l.editorLegacyObservations,
            'organization_removal_unsupported' => l.editorOrgRemoveBlocked,
            'conflict' => l.editorConflict,
            'invalid_response' || 'local_storage' => l.editorError,
            _ => failure.message,
          }
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            controller.state == ProjectSaveState.synced
                ? AppIcons.confirmed
                : controller.state == ProjectSaveState.error
                ? AppIcons.warning
                : AppIcons.save,
            size: 17,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: Theme.of(context).textTheme.bodySmall),
                if (controller.state == ProjectSaveState.error &&
                    detail != null &&
                    detail != text)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      detail,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          if (controller.state == ProjectSaveState.error &&
              !controller.conflict)
            TextButton(
              onPressed: () {
                controller.offline = false;
                controller.save();
              },
              child: Text(l.retry),
            ),
        ],
      ),
    );
  }
}

class ProjectEditorPage extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final Widget? footer;
  final Widget? action;
  final bool wash, eager;
  const ProjectEditorPage({
    super.key,
    required this.title,
    required this.children,
    this.footer,
    this.action,
    this.wash = false,
    this.eager = false,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            minimumSize: const Size(48, 48),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(48, 48),
            textStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      child: Scaffold(
        appBar: ProjectEditorAppBar(
          title: title,
          actions: [if (action != null) action!],
        ),
        body: BrandWash(
          enabled: wash,
          child: SafeArea(
            top: false,
            bottom: false,
            child: eager
                ? SingleChildScrollView(
                    padding: const ScreenInsets.fromLTRB(20, 16, 20, 28),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  )
                : ListView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const ScreenInsets.fromLTRB(20, 16, 20, 28),
                    children: children,
                  ),
          ),
        ),
        bottomNavigationBar: footer == null
            ? null
            : SafeArea(
                top: false,
                child: Padding(
                  padding: ScreenInsets.fromLTRB(
                    20,
                    10,
                    20,
                    12 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: footer,
                ),
              ),
      ),
    );
  }
}

class ProjectEditorAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final List<Widget> actions;
  const ProjectEditorAppBar({
    super.key,
    required this.title,
    this.actions = const [],
  });
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
      iconTheme: IconThemeData(color: theme.colorScheme.onSurface),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ),
      actions: actions,
    );
  }
}

/// Shared requirement status used by the review screen and tests.
List<(String, bool)> projectRequirements(
  ProjectEditorDocument d,
  AppLocalizations l,
) => [
  (l.editorInfo, d.informationReady),
  (l.editorForm, d.formReady),
  (l.editorSettings, d.settingsReady),
  (l.editorMap, true),
];
