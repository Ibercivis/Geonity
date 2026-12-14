import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_icons.dart';

class MapContextHeader extends StatelessWidget {
  final String name;
  final int? count;
  final bool loading, offline;
  final int pending;
  final VoidCallback onBack, onRefresh;
  const MapContextHeader({
    super.key,
    required this.name,
    this.count,
    this.loading = false,
    this.offline = false,
    this.pending = 0,
    required this.onBack,
    required this.onRefresh,
  });
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      elevation: 3,
      shadowColor: cs.shadow.withValues(alpha: .16),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          children: [
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: onBack,
              icon: const Icon(AppIcons.back),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    loading
                        ? l.exploreLoading
                        : count == null
                        ? l.uxObservationCountUnavailable
                        : l.homeObservationCount(count!),
                    key: const ValueKey('map-observation-count'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (offline || pending > 0)
                    Text(
                      pending > 0
                          ? l.offlinePendingBadge(pending)
                          : l.offlineModeBadge,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l.retry,
              onPressed: loading ? null : onRefresh,
              icon: const Icon(AppIcons.refresh),
            ),
          ],
        ),
      ),
    );
  }
}
