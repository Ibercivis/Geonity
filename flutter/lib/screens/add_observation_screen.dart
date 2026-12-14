import '../theme/screen_insets.dart';
import '../widgets/read_only_value_field.dart';
import '../utils/thumbnail_decode.dart';
import '../theme/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart'
    hide ImageSource;
import '../l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/image_utils.dart';
import 'dart:io';
import '../models/observation_field.dart';
import '../services/connection_helper.dart';
import '../services/observation_service.dart';
import '../services/offline_service.dart';
import '../services/sync_service.dart';
import '../widgets/audio_recorder_field.dart';
import 'dart:async';
import '../services/observation_location_controller.dart';
import '../widgets/observation_location_map.dart';
import '../widgets/observation_question_card.dart';
import '../theme/observation_surfaces.dart';
import 'adjust_observation_location_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'qr_scanner_screen.dart';

class AddObservationScreen extends StatefulWidget {
  final int fieldFormId;
  final int projectId;
  final double latitude;
  final double longitude;
  final List<ObservationField> fields;
  final String? postObservationMessage;
  final bool showPostMessage;
  final Position? initialPosition;
  final bool showCoordinates;
  final ObservationPositionSource? positionSource;
  final ObservationMapBuilder? mapBuilder;
  final ObservationService? observationService;
  final OfflineService? offlineService;
  final Future<bool> Function()? connectionCheck;
  final Future<File?> Function(ImageSource source)? imagePicker;

  const AddObservationScreen({
    super.key,
    required this.fieldFormId,
    required this.projectId,
    required this.latitude,
    required this.longitude,
    required this.fields,
    this.postObservationMessage,
    this.showPostMessage = true,
    this.initialPosition,
    this.showCoordinates = true,
    this.positionSource,
    this.mapBuilder,
    this.observationService,
    this.offlineService,
    this.connectionCheck,
    this.imagePicker,
  });

  @override
  State<AddObservationScreen> createState() => _AddObservationScreenState();
}

class _AddObservationScreenState extends State<AddObservationScreen>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  late final _observationService =
      widget.observationService ?? ObservationService();
  late final _offlineService = widget.offlineService ?? OfflineService();
  final Map<String, dynamic> _formData = {};
  final Map<String, List<File>> _imageData = {};
  final Map<String, File> _audioData = {};
  bool _isSubmitting = false;
  bool _pickingImage = false;
  final ScrollController _scrollController = ScrollController(
    keepScrollOffset: false,
  );
  late final ObservationLocationController _location;
  bool _isSatelliteView = false;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _location = ObservationLocationController(
      selection: ObservationLocationSelection(
        widget.latitude,
        widget.longitude,
        fix: widget.initialPosition,
      ),
      source: widget.positionSource,
    );
    WidgetsBinding.instance.addObserver(this);
    unawaited(_location.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_expanded) {
      unawaited(_location.start());
    } else {
      unawaited(_location.pause());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _location.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _expandMap({bool proposeGps = false}) async {
    if (_expanded || _isSubmitting) return;
    FocusScope.of(context).unfocus();
    _expanded = true;
    await _location.pause();
    if (!mounted) return;
    final selection = await Navigator.push<ObservationLocationSelection>(
      context,
      MaterialPageRoute(
        builder: (_) => AdjustObservationLocationScreen(
          initial: _location.selection,
          positionSource: widget.positionSource,
          mapBuilder: widget.mapBuilder,
          satellite: _isSatelliteView,
          showCoordinates: widget.showCoordinates,
          proposeGps: proposeGps,
        ),
      ),
    );
    if (!mounted) return;
    _expanded = false;
    if (selection != null) _location.useSelection(selection);
    unawaited(_location.start());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final background = ObservationSurfaces.background(context);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: colors.onSurface,
        systemOverlayStyle: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: l.close,
          icon: const Icon(AppIcons.close),
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
        ),
        title: Text(l.addObservationTitle),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const ScreenInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: _isSubmitting || _pickingImage
                ? null
                : _submitObservation,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.send, size: 22),
            label: Text(l.addObservationSubmit, textAlign: TextAlign.center),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: AbsorbPointer(
          absorbing: _isSubmitting || _pickingImage,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scrollController,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const ScreenInsets.fromLTRB(16, 8, 16, 16),
              // Keep all fields mounted: scrolling and route changes must retain responses.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    decoration: ObservationSurfaces.card(context),
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            height: 220,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child:
                                      widget.mapBuilder?.call(
                                        context,
                                        _location,
                                        _isSatelliteView,
                                      ) ??
                                      ObservationSelectionMap(
                                        location: _location,
                                        satellite: _isSatelliteView,
                                      ),
                                ),
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  right: 68,
                                  child: ObservationAccuracyBadge(
                                    controller: _location,
                                  ),
                                ),
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: Column(
                                    children: [
                                      ObservationMapControl(
                                        icon: AppIcons.expandMap,
                                        label: l.observationExpandMap,
                                        onPressed: _expandMap,
                                      ),
                                      const SizedBox(height: 8),
                                      ObservationMapControl(
                                        icon: AppIcons.locate,
                                        label: l.observationRecenter,
                                        onPressed: () => _location.confirmed
                                            ? unawaited(
                                                _expandMap(proposeGps: true),
                                              )
                                            : unawaited(_location.recenter()),
                                      ),
                                      const SizedBox(height: 8),
                                      ObservationMapControl(
                                        icon: AppIcons.space,
                                        label: l.observationMapStyle,
                                        onPressed: () => setState(
                                          () => _isSatelliteView =
                                              !_isSatelliteView,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                          child: ListenableBuilder(
                            listenable: _location,
                            builder: (context, _) => Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  AppIcons.info,
                                  size: 17,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _location.confirmed
                                        ? l.observationConfirmedHint
                                        : _location.manual
                                        ? l.observationManualHint
                                        : _location.fresh
                                        ? l.observationGpsLive
                                        : l.observationLocationReview,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final field in widget.fields)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildFieldWidget(field),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldWidget(ObservationField field) => ObservationQuestionCard(
    key: ValueKey('observation-question-${field.id}'),
    field: field,
    child: _buildInputWidget(field),
  );

  Widget _buildInputWidget(ObservationField field) {
    final colorScheme = Theme.of(context).colorScheme;
    // Normalizar el tipo de campo a minúsculas para comparación
    final fieldType = field.fieldType.toUpperCase();

    switch (fieldType) {
      case 'TEXT':
      case 'TEXTAREA':
      case 'STR':
        return TextFormField(
          maxLines: fieldType == 'TEXTAREA' ? 4 : 1,
          initialValue: _formData[field.id.toString()]?.toString(),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(
              context,
            )!.fieldEnter(field.label.toLowerCase()),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          validator: field.required
              ? (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.fieldRequired
                    : null
              : null,
          onChanged: (value) => _formData[field.id.toString()] = value,
          onSaved: (value) => _formData[field.id.toString()] = value ?? '',
        );

      case 'NUM':
      case 'NUMBER':
        return TextFormField(
          keyboardType: TextInputType.number,
          initialValue: _formData[field.id.toString()]?.toString(),
          decoration: InputDecoration(
            hintText: AppLocalizations.of(
              context,
            )!.fieldEnter(field.label.toLowerCase()),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
          ),
          validator: field.required
              ? (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.fieldRequired
                    : null
              : null,
          onChanged: (value) => _formData[field.id.toString()] = value,
          onSaved: (value) => _formData[field.id.toString()] = value ?? '',
        );

      case 'DATE':
        return ReadOnlyValueField(
          decoration: InputDecoration(
            hintText: AppLocalizations.of(context)!.fieldSelectDate,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            suffixIcon: const Icon(AppIcons.calendar),
          ),
          value: _formData[field.id.toString()]?.toString() ?? '',
          onTap: () async {
            final date = await showDatePicker(
              switchToInputEntryModeIcon: const Icon(AppIcons.edit),
              switchToCalendarEntryModeIcon: const Icon(AppIcons.calendar),
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (mounted && date != null) {
              setState(() {
                // Formato ISO 8601 (YYYY-MM-DD) requerido por Django
                _formData[field.id.toString()] =
                    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
              });
            }
          },
          validator: field.required
              ? (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.fieldRequired
                    : null
              : null,
        );

      case 'BOOL':
      case 'BOOLEAN':
        return SwitchListTile(
          value: _formData[field.id.toString()] ?? false,
          onChanged: (value) {
            setState(() {
              _formData[field.id.toString()] = value;
            });
          },
          title: Text(
            _formData[field.id.toString()] == true
                ? AppLocalizations.of(context)!.boolYes
                : AppLocalizations.of(context)!.boolNo,
          ),
          contentPadding: EdgeInsets.zero,
        );

      case 'CHOICE':
        if (field.choices == null || field.choices!.isEmpty) {
          return TextFormField(
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(
                context,
              )!.fieldEnter(field.label.toLowerCase()),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            validator: field.required
                ? (value) => value == null || value.isEmpty
                      ? AppLocalizations.of(context)!.fieldRequired
                      : null
                : null,
            onSaved: (value) => _formData[field.id.toString()] = value ?? '',
          );
        }
        {
          final key = field.id.toString();
          final isOther = _formData['${key}_is_other'] == true;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                itemHeight: null,
                icon: const Icon(AppIcons.expand),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                hint: Text(
                  AppLocalizations.of(
                    context,
                  )!.fieldSelect(field.label.toLowerCase()),
                ),
                value: isOther ? '__other__' : (_formData[key] as String?),
                items: [
                  ...List.generate(field.choices!.length, (i) {
                    final label = field.choices![i];
                    final value = field.choiceValues?[i] ?? label;
                    return DropdownMenuItem(value: value, child: Text(label));
                  }),
                  if (field.allowOther)
                    DropdownMenuItem(
                      value: '__other__',
                      child: Text(AppLocalizations.of(context)!.other),
                    ),
                ],
                validator: field.required
                    ? (value) {
                        if (value == null)
                          return AppLocalizations.of(context)!.fieldRequired;
                        if (value == '__other__') {
                          final text = _formData[key];
                          if (text == null || (text as String).isEmpty)
                            return AppLocalizations.of(context)!.fieldRequired;
                        }
                        return null;
                      }
                    : null,
                onChanged: (value) {
                  setState(() {
                    if (value == '__other__') {
                      _formData['${key}_is_other'] = true;
                      _formData[key] = null;
                    } else {
                      _formData['${key}_is_other'] = false;
                      _formData[key] = value;
                    }
                  });
                },
              ),
              if (isOther) ...[
                const SizedBox(height: 8),
                TextFormField(
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.specify,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (text) => _formData[key] = text,
                  validator: field.required
                      ? (value) => value == null || value.isEmpty
                            ? AppLocalizations.of(context)!.fieldRequired
                            : null
                      : null,
                ),
              ],
            ],
          );
        }

      case 'MCHOICE':
        if (field.choices == null || field.choices!.isEmpty) {
          return Text(
            AppLocalizations.of(context)!.noOptionsDefined,
            style: TextStyle(color: colorScheme.onSurfaceVariant),
          );
        }
        {
          final key = field.id.toString();
          // La selección se replica en _formData ('${key}_selected') para que
          // sobreviva si el FormField se reconstruye; el estado interno solo
          // vive mientras el widget esté montado.
          return FormField<List<String>>(
            initialValue:
                (_formData['${key}_selected'] as List?)?.cast<String>() ??
                const [],
            validator: field.required
                ? (value) =>
                      (value == null ||
                          value.where((v) => v != '__other__').isEmpty)
                      ? AppLocalizations.of(context)!.selectAtLeastOneOption
                      : null
                : null,
            onSaved: (value) {
              if (value == null) {
                _formData[key] = [];
                return;
              }
              final result = value.where((v) => v != '__other__').toList();
              if (value.contains('__other__')) {
                final otherText = _formData['${key}_other_text'] as String?;
                if (otherText != null && otherText.isNotEmpty)
                  result.add(otherText);
              }
              _formData[key] = result;
            },
            builder: (formState) {
              final isOtherChecked =
                  formState.value?.contains('__other__') ?? false;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...List.generate(field.choices!.length, (i) {
                    final label = field.choices![i];
                    final value = field.choiceValues?[i] ?? label;
                    return CheckboxListTile(
                      title: Text(label),
                      value: formState.value?.contains(value) ?? false,
                      onChanged: (checked) {
                        final current = List<String>.from(
                          formState.value ?? [],
                        );
                        checked == true
                            ? current.add(value)
                            : current.remove(value);
                        _formData['${key}_selected'] = current;
                        formState.didChange(current);
                      },
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    );
                  }),
                  if (field.allowOther) ...[
                    CheckboxListTile(
                      title: Text(AppLocalizations.of(context)!.other),
                      value: isOtherChecked,
                      onChanged: (checked) {
                        final current = List<String>.from(
                          formState.value ?? [],
                        );
                        if (checked == true) {
                          current.add('__other__');
                        } else {
                          current.remove('__other__');
                          setState(() => _formData['${key}_other_text'] = null);
                        }
                        _formData['${key}_selected'] = current;
                        formState.didChange(current);
                        setState(() {});
                      },
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                    if (isOtherChecked)
                      Padding(
                        padding: const EdgeInsets.only(left: 16, bottom: 8),
                        child: TextFormField(
                          initialValue:
                              _formData['${key}_other_text'] as String?,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.specify,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (text) => setState(
                            () => _formData['${key}_other_text'] = text,
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? AppLocalizations.of(context)!.fieldRequired
                              : null,
                        ),
                      ),
                  ],
                  if (formState.hasError)
                    Padding(
                      padding: const EdgeInsets.only(top: 4, left: 4),
                      child: Text(
                        formState.errorText!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              );
            },
          );
        }

      case 'AUDIO':
        return FormField<File>(
          initialValue: _audioData[field.id.toString()],
          validator: field.required
              ? (value) => value == null
                    ? AppLocalizations.of(context)!.fieldRequired
                    : null
              : null,
          builder: (formState) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AudioRecorderField(
                  questionId: field.id.toString(),
                  initial: _audioData[field.id.toString()],
                  onChanged: (file) {
                    setState(() {
                      if (file == null) {
                        _audioData.remove(field.id.toString());
                      } else {
                        _audioData[field.id.toString()] = file;
                      }
                    });
                    formState.didChange(file);
                  },
                ),
                if (formState.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(
                      formState.errorText!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            );
          },
        );

      case 'IMG':
      case 'IMAGE':
        return FormField<List<File>>(
          initialValue: _imageData[field.id.toString()] ?? const [],
          validator: (value) =>
              field.required && (value == null || value.isEmpty)
              ? AppLocalizations.of(context)!.fieldRequired
              : null,
          builder: (state) => _buildImages(field, state),
        );

      case 'QR':
      case 'BARCODE':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReadOnlyValueField(
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.fieldScanCode,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                suffixIcon: IconButton(
                  icon: const Icon(AppIcons.scan),
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const QRScannerScreen(),
                      ),
                    );
                    if (mounted && result != null) {
                      setState(() {
                        _formData[field.id.toString()] = result;
                      });
                    }
                  },
                ),
              ),
              value: _formData[field.id.toString()]?.toString() ?? '',
              validator: field.required
                  ? (value) => value == null || value.isEmpty
                        ? AppLocalizations.of(context)!.fieldRequired
                        : null
                  : null,
            ),
          ],
        );

      default:
        return TextFormField(
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: AppLocalizations.of(
              context,
            )!.fieldEnter(field.label.toLowerCase()),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          validator: field.required
              ? (value) => value == null || value.isEmpty
                    ? AppLocalizations.of(context)!.fieldRequired
                    : null
              : null,
          onSaved: (value) => _formData[field.id.toString()] = value ?? '',
        );
    }
  }

  Widget _buildImages(
    ObservationField field,
    FormFieldState<List<File>> state,
  ) {
    final colors = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final files = _imageData[field.id.toString()] ?? <File>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (files.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final file in files)
                SizedBox(
                  width: 128,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          file,
                          cacheWidth: thumbnailDecodeWidth(context, 128),
                          width: 128,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => SizedBox(
                            height: 100,
                            child: Center(
                              child: Icon(
                                AppIcons.brokenImage,
                                color: colors.error,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            tooltip: l.observationReplaceImage,
                            icon: const Icon(AppIcons.edit, size: 20),
                            onPressed: () async {
                              await _pickImage(
                                field.id.toString(),
                                replacing: file,
                              );
                              if (mounted)
                                state.didChange(
                                  List.of(
                                    _imageData[field.id.toString()] ?? [],
                                  ),
                                );
                            },
                          ),
                          IconButton(
                            tooltip: l.delete,
                            icon: const Icon(AppIcons.delete, size: 20),
                            onPressed: () {
                              setState(
                                () => _imageData[field.id.toString()]!.remove(
                                  file,
                                ),
                              );
                              state.didChange(
                                List.of(_imageData[field.id.toString()]!),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: () async {
            await _pickImage(field.id.toString());
            if (mounted)
              state.didChange(List.of(_imageData[field.id.toString()] ?? []));
          },
          icon: const Icon(AppIcons.addPhoto, size: 23),
          label: Text(l.fieldAddImage),
          style: OutlinedButton.styleFrom(
            backgroundColor: colors.primaryContainer.withValues(alpha: .45),
            side: BorderSide(color: colors.primary.withValues(alpha: .35)),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(13),
            ),
          ),
        ),
        if (state.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              state.errorText!,
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Future<void> _pickImage(String fieldId, {File? replacing}) async {
    if (_pickingImage || _isSubmitting) return;
    setState(() => _pickingImage = true);
    try {
      // Mostrar diálogo para elegir entre cámara y galería
      final source = await showDialog<ImageSource>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.imagePickerTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.camera, color: Colors.blue),
                title: Text(AppLocalizations.of(context)!.imagePickerTakePhoto),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(AppIcons.gallery, color: Colors.blue),
                title: Text(
                  AppLocalizations.of(context)!.imagePickerChooseGallery,
                ),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );

      if (!mounted || source == null) return;

      final pickedFile = widget.imagePicker != null
          ? await widget.imagePicker!(source)
          : await ImagePicker()
                .pickImage(source: source)
                .then((image) => image == null ? null : File(image.path));

      if (mounted && pickedFile != null) {
        final compressed = await compressImageIfNeeded(pickedFile);
        if (!mounted) return;
        setState(() {
          final files = List<File>.of(_imageData[fieldId] ?? []);
          final index = replacing == null ? -1 : files.indexOf(replacing);
          if (index >= 0) {
            files[index] = compressed;
          } else {
            files.add(compressed);
          }
          _imageData[fieldId] = files;
        });
      }
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.observationImageLoadError,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _showPostObservationDialog({bool synced = true}) async {
    if (!widget.showPostMessage || !mounted) return;
    final customMessage = widget.postObservationMessage;
    final hasMessage =
        customMessage != null &&
        customMessage
            .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), '')
            .trim()
            .isNotEmpty;
    final l10n = AppLocalizations.of(context)!;
    final message = !synced
        ? l10n.offlineObservationSaved
        : hasMessage
        ? customMessage
        : l10n.observationCreated;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: HtmlWidget(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  Future<void> _submitObservation() async {
    if (_isSubmitting || _pickingImage) return;
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      await Scrollable.ensureVisible(
        errors.first.context,
        duration: const Duration(milliseconds: 250),
        alignment: .15,
      );
      return;
    }

    _formKey.currentState!.save();
    // Freeze one exact pair BEFORE connectivity, media or any other await.
    final location = _location.confirmedSelection ?? _location.selection;

    setState(() => _isSubmitting = true);

    try {
      final isOnline =
          await (widget.connectionCheck?.call() ??
              ConnectionHelper.hasInternetConnection());

      if (isOnline) {
        // ── Online: submit directly ──────────────────────────────────────────
        final success = await _observationService.createObservation(
          fieldFormId: widget.fieldFormId,
          latitude: location.latitude,
          longitude: location.longitude,
          data: _formData,
          images: _imageData,
          audios: _audioData,
        );

        if (mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context)!.observationCreated),
                backgroundColor: Colors.green,
              ),
            );
            await _showPostObservationDialog();
            if (mounted) Navigator.pop(context, true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.observationCreateError,
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // ── Offline: save to local queue ─────────────────────────────────────
        await _offlineService.enqueueObservation(
          fieldFormId: widget.fieldFormId,
          projectId: widget.projectId,
          latitude: location.latitude,
          longitude: location.longitude,
          data: _formData,
          images: _imageData,
          audios: _audioData,
        );
        SyncService().refreshPendingCount();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppLocalizations.of(context)!.offlineObservationSaved,
              ),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
          await _showPostObservationDialog(synced: false);
          if (mounted) Navigator.pop(context, true);
        }
      }
    } catch (e) {
      debugPrint('Error submitting observation: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.observationCreateError),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
