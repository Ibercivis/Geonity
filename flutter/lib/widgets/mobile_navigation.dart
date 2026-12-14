import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'brand_wash.dart';

class MobileNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const MobileNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(AppIcons.home),
            activeIcon: const Icon(AppIcons.homeSelected),
            label: l10n.navHome,
          ),
          BottomNavigationBarItem(
            icon: const Icon(AppIcons.search),
            activeIcon: const Icon(AppIcons.searchSelected),
            label: l10n.navExplore,
          ),
          BottomNavigationBarItem(
            icon: const Icon(AppIcons.space),
            activeIcon: const Icon(AppIcons.spaceSelected),
            label: l10n.mySpace,
          ),
        ],
        currentIndex: selectedIndex,
        iconSize: 24,
        type: BottomNavigationBarType.fixed,
        onTap: onSelected,
      ),
    );
  }
}

class PersonalSpaceHeader extends StatelessWidget {
  final bool management;
  final ValueChanged<bool> onChanged;
  const PersonalSpaceHeader({
    super.key,
    this.management = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BrandWash(
      child: Padding(
        padding: const ScreenInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.mySpace,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            PersonalSpaceTabs(
              value: management,
              left: l10n.spaceParticipation,
              right: l10n.spaceManagement,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

/// Local personal-space switch, also used for projects/drafts in Management.
class PersonalSpaceTabs extends StatelessWidget {
  final bool value;
  final String left;
  final String right;
  final ValueChanged<bool> onChanged;
  const PersonalSpaceTabs({
    super.key,
    required this.value,
    required this.left,
    required this.right,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final option in [false, true])
              Expanded(
                child: Semantics(
                  selected: value == option,
                  child: TextButton(
                    onPressed: () => onChanged(option),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 12,
                      ),
                      backgroundColor: value == option
                          ? cs.surface
                          : Colors.transparent,
                      foregroundColor: value == option
                          ? cs.primary
                          : cs.onSurfaceVariant,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(
                            fontSize: 14,
                            fontWeight: value == option
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                    child: Text(
                      option ? right : left,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ExploreTypeSelector extends StatelessWidget {
  final bool organizations;
  final ValueChanged<bool> onChanged;
  const ExploreTypeSelector({
    super.key,
    this.organizations = false,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const ScreenInsets.fromLTRB(20, 12, 20, 8),
      child: _SectionSwitch(
        value: organizations,
        left: l10n.spaceProjectTab,
        right: l10n.navOrganizations,
        onChanged: onChanged,
      ),
    );
  }
}

class _SectionSwitch extends StatelessWidget {
  final bool value;
  final String left;
  final String right;
  final ValueChanged<bool> onChanged;
  const _SectionSwitch({
    required this.value,
    required this.left,
    required this.right,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: false,
          label: Text(left, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
        ButtonSegment(
          value: true,
          label: Text(right, maxLines: 2, overflow: TextOverflow.ellipsis),
        ),
      ],
      selected: {value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    ),
  );
}
