import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../services/installed_app.dart';

/// What a build the API no longer accepts shows at launch. It has no way past it:
/// the only way on is to install a newer build.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key, required this.update});

  final RequiredUpdate update;

  static final _googlePlay =
      Uri.parse('https://play.google.com/store/apps/details?id=es.ibercivis.geonity');
  static final _appStore = Uri.parse('https://apps.apple.com/app/id6478667802');

  Future<void> _open(BuildContext context, Uri page) async {
    var opened = false;
    try {
      opened = await launchUrl(page, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Could not open the page to update: $e');
    }
    if (opened || !context.mounted) return;
    // The address, so that it can still be typed somewhere else.
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$page')));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // An iPhone installs from the App Store only, whatever page the API names.
    final page = Theme.of(context).platform == TargetPlatform.iOS
        ? _appStore
        : update.downloadPage ?? _googlePlay;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.system_update, size: 64),
                const SizedBox(height: 24),
                Text(
                  l10n.updateRequiredTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(l10n.updateRequiredBody, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                Text(l10n.updateRequiredKeepObservations, textAlign: TextAlign.center),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: () => _open(context, page),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(l10n.updateRequiredButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
