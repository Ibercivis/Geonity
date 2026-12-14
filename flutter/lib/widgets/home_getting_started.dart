import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_icons.dart';

/// A small, dismissible explanation. Actual project navigation stays in cards.
class HomeGettingStarted extends StatelessWidget {
  final VoidCallback? onHide;
  const HomeGettingStarted({super.key, this.onHide});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final entries = [
      (AppIcons.discover, l.homeGuideExplore, l.homeGuideExploreBody),
      (
        AppIcons.observations,
        l.homeGuideParticipate,
        l.homeGuideParticipateBody,
      ),
      (Icons.add_circle_outline, l.homeGuideCreate, l.homeGuideCreateBody),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.homeGuideTitle,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(onPressed: onHide, child: Text(l.homeGuideHide)),
              ],
            ),
            for (final (icon, title, body) in entries)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cs.primary.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, size: 21, color: cs.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            body,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
