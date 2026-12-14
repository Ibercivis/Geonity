import '../theme/screen_insets.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../utils/multilingual_utils.dart';

class ProjectTopicSelector extends StatefulWidget {
  final List<Map<String, dynamic>> topics;
  final Set<int> selected;
  const ProjectTopicSelector({
    super.key,
    required this.topics,
    required this.selected,
  });
  @override
  State<ProjectTopicSelector> createState() => _ProjectTopicSelectorState();
}

class _ProjectTopicSelectorState extends State<ProjectTopicSelector> {
  late final Set<int> _selected = {...widget.selected};
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final topics = widget.topics
        .where(
          (t) => localizedText(
            t['topic'],
          ).toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .78,
        child: Padding(
          padding: const ScreenInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.uxSelectTopics,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('project-topic-search'),
                decoration: InputDecoration(
                  hintText: l.searchHint,
                  prefixIcon: const Icon(AppIcons.search),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: topics.isEmpty
                    ? Center(child: Text(l.exploreNoResults))
                    : ListView.builder(
                        itemCount: topics.length,
                        itemBuilder: (context, i) {
                          final topic = topics[i];
                          return CheckboxListTile(
                            title: Text(localizedText(topic['topic'])),
                            value: _selected.contains(topic['id']),
                            onChanged: (v) => setState(() {
                              if (v == true) {
                                _selected.add(topic['id'] as int);
                              } else {
                                _selected.remove(topic['id']);
                              }
                            }),
                          );
                        },
                      ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, _selected),
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
