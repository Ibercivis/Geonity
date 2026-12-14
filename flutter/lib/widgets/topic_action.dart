import 'package:flutter/material.dart';
import '../screens/topic_explore_screen.dart';
import '../l10n/app_localizations.dart';

/// Shared Home/Explore topic surface. Overflow gets its own independent pill.
class TopicPill extends StatelessWidget {
  final String label;
  const TopicPill(this.label, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 11,
        height: 1.2,
        color: Theme.of(context).colorScheme.onPrimaryContainer,
      ),
    ),
  );
}

/// An existing tag's visual child, with an independent tap/keyboard action.
class TopicAction extends StatelessWidget {
  final int id;
  final String label;
  final Widget child;
  const TopicAction({
    super.key,
    required this.id,
    required this.label,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    label: label,
    child: InkWell(
      onTap: () => openTopicExplorer(context, id),
      borderRadius: BorderRadius.circular(20),
      child: child,
    ),
  );
}

class TopicOverflow extends StatelessWidget {
  final List<MapEntry<int, String>> topics;
  final Widget child;
  const TopicOverflow({super.key, required this.topics, required this.child});
  @override
  Widget build(BuildContext context) => PopupMenuButton<int>(
    tooltip: AppLocalizations.of(context)!.exploreThemes,
    onSelected: (id) => openTopicExplorer(context, id),
    itemBuilder: (_) => [
      for (final topic in topics)
        PopupMenuItem(value: topic.key, child: Text(topic.value)),
    ],
    child: child,
  );
}
