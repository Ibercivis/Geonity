import '../theme/screen_insets.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/observation_location_controller.dart';
import '../theme/app_icons.dart';
import '../widgets/observation_location_map.dart';

class AdjustObservationLocationScreen extends StatefulWidget {
  final ObservationLocationSelection initial;
  final ObservationPositionSource? positionSource;
  final ObservationMapBuilder? mapBuilder;
  final bool showCoordinates;
  final bool satellite;
  final bool proposeGps;
  const AdjustObservationLocationScreen({
    super.key,
    required this.initial,
    this.positionSource,
    this.mapBuilder,
    this.showCoordinates = true,
    this.satellite = false,
    this.proposeGps = false,
  });
  @override
  State<AdjustObservationLocationScreen> createState() =>
      _AdjustObservationLocationScreenState();
}

class _AdjustObservationLocationScreenState
    extends State<AdjustObservationLocationScreen>
    with WidgetsBindingObserver {
  late final ObservationLocationController _location;
  late bool _satellite;
  @override
  void initState() {
    super.initState();
    _satellite = widget.satellite;
    _location = ObservationLocationController(
      selection: widget.initial,
      editing: true,
      source: widget.positionSource,
    );
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startEditor());
  }

  Future<void> _startEditor() async {
    await _location.start();
    if (mounted && widget.proposeGps) await _location.recenter();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_location.start());
    } else {
      unawaited(_location.pause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _location.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child:
                widget.mapBuilder?.call(context, _location, _satellite) ??
                ObservationSelectionMap(
                  location: _location,
                  satellite: _satellite,
                  cameraPadding: EdgeInsets.only(
                    top: MediaQuery.paddingOf(context).top + 128,
                    bottom: MediaQuery.sizeOf(context).height * .48,
                  ),
                ),
          ),
          SafeArea(
            child: Padding(
              padding: const ScreenInsets.all(16),
              child: Column(
                children: [
                  Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(24),
                    elevation: 1,
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).backButtonTooltip,
                          icon: const Icon(AppIcons.back),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 4,
                            ),
                            child: Text(
                              l.observationAdjustLocation,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.topLeft,
                          child: ObservationAccuracyBadge(
                            controller: _location,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        children: [
                          ObservationMapControl(
                            icon: AppIcons.locate,
                            label: l.observationRecenter,
                            onPressed: () => unawaited(_location.recenter()),
                          ),
                          const SizedBox(height: 10),
                          ObservationMapControl(
                            icon: AppIcons.space,
                            label: l.observationMapStyle,
                            onPressed: () =>
                                setState(() => _satellite = !_satellite),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              color: colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const ScreenInsets.fromLTRB(20, 14, 20, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * .48,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 36,
                              height: 4,
                              decoration: BoxDecoration(
                                color: colors.outlineVariant,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ListenableBuilder(
                            listenable: _location,
                            builder: (context, _) => Row(
                              children: [
                                Icon(AppIcons.location, color: colors.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (widget.showCoordinates)
                                        Text(
                                          '${_location.selection.latitude.toStringAsFixed(5)}, ${_location.selection.longitude.toStringAsFixed(5)}',
                                          key: const ValueKey(
                                            'selected-coordinates',
                                          ),
                                          style: Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                        ),
                                      Text(
                                        observationLocationLabel(
                                          context,
                                          _location,
                                        ),
                                        style: TextStyle(
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l.observationConfirmationHint,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.observationGpsDisclaimer,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: () =>
                                Navigator.pop(context, _location.confirm()),
                            child: Text(l.observationUseLocation),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
