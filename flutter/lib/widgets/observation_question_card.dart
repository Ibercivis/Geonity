import 'package:flutter/material.dart';
import '../models/observation_field.dart';
import '../theme/app_icons.dart';
import '../theme/observation_surfaces.dart';

IconData observationQuestionIcon(String type) => switch (type.toUpperCase()) {
  'NUM' || 'NUMBER' => AppIcons.number,
  'DATE' => AppIcons.calendar,
  'IMG' || 'IMAGE' => AppIcons.image,
  'AUDIO' => AppIcons.microphone,
  'CHOICE' => AppIcons.singleChoice,
  'MCHOICE' || 'BOOL' || 'BOOLEAN' => AppIcons.checklist,
  'QR' || 'BARCODE' => AppIcons.scan,
  _ => AppIcons.text,
};

class ObservationQuestionCard extends StatelessWidget {
  final ObservationField field;
  final Widget child;
  const ObservationQuestionCard({
    super.key,
    required this.field,
    required this.child,
  });
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: ObservationSurfaces.card(context),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      observationQuestionIcon(field.fieldType),
                      size: 19,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: field.label),
                          if (field.required)
                            TextSpan(
                              text: ' *',
                              style: TextStyle(color: colors.error),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              if (field.helpText.trim().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  field.helpText,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
