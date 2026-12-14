import '../theme/screen_insets.dart';
import '../theme/app_icons.dart';
import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/image_utils.dart';
import '../l10n/app_localizations.dart';
import '../services/organization_service.dart';
import '../utils/multilingual_utils.dart';
import '../config/app_config.dart';
import '../widgets/html_rich_editor.dart';
import '../theme/observation_surfaces.dart';

class CreateOrganizationScreen extends StatefulWidget {
  final int? organizationId;
  final OrganizationService? organizationService;

  const CreateOrganizationScreen({
    super.key,
    this.organizationId,
    this.organizationService,
  });

  @override
  State<CreateOrganizationScreen> createState() =>
      _CreateOrganizationScreenState();
}

class _CreateOrganizationScreenState extends State<CreateOrganizationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _urlController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactMailController = TextEditingController();
  final _editorKey = GlobalKey<HtmlRichEditorState>();
  late final _organizationService =
      widget.organizationService ?? OrganizationService();

  File? _logoImage;
  File? _coverImage;
  String? _existingLogoUrl;
  String? _existingCoverUrl;
  String _descriptionHtml = '';

  List<Map<String, dynamic>> _organizationTypes = [];
  List<int> _selectedTypeIds = [];

  bool _isGlobal = true;
  List<String> _selectedCountryCodes = [];

  bool _isSubmitting = false;
  bool _isLoadingData = false;
  bool _loadFailed = false;
  Map<String, String> _serverErrors = {};

  // Preserves other-language translations from the server
  Map<String, dynamic> _descriptionTranslations = {};

  bool get _isEditMode => widget.organizationId != null;

  @override
  void initState() {
    super.initState();
    _loadTypes();
    if (_isEditMode) _loadOrganizationData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _contactNameController.dispose();
    _contactMailController.dispose();
    super.dispose();
  }

  Future<void> _loadTypes() async {
    final types = await _organizationService.getOrganizationTypes();
    if (mounted) setState(() => _organizationTypes = types);
  }

  Future<void> _loadOrganizationData() async {
    setState(() {
      _isLoadingData = true;
      _loadFailed = false;
    });
    try {
      final data = await _organizationService.getOrganizationDetailRaw(
        widget.organizationId!,
      );
      if (!mounted) return;
      if (data == null) {
        setState(() => _loadFailed = true);
        return;
      }

      // Parse existing description translations (raw map)
      final rawDesc = data['description'];
      String descHtml = '';
      if (rawDesc is Map) {
        _descriptionTranslations = Map<String, dynamic>.from(rawDesc);
        descHtml = localizedText(rawDesc);
      } else if (rawDesc is String && rawDesc.isNotEmpty) {
        try {
          final decoded = jsonDecode(rawDesc);
          if (decoded is Map) {
            _descriptionTranslations = Map<String, dynamic>.from(decoded);
            descHtml = localizedText(decoded);
          } else {
            descHtml = rawDesc;
          }
        } catch (_) {
          descHtml = rawDesc;
        }
      }

      // Existing images
      String? logoUrl;
      final logoRaw = data['logo'];
      if (logoRaw is String && logoRaw.isNotEmpty) {
        logoUrl = logoRaw.startsWith('http')
            ? logoRaw
            : '${AppConfig.baseUrl}$logoRaw';
      } else if (logoRaw is List && logoRaw.isNotEmpty) {
        final img = logoRaw[0]['image'] as String?;
        if (img != null)
          logoUrl = img.startsWith('http') ? img : '${AppConfig.baseUrl}$img';
      }

      String? coverUrl;
      final coverRaw = data['cover'];
      if (coverRaw is String && coverRaw.isNotEmpty) {
        coverUrl = coverRaw.startsWith('http')
            ? coverRaw
            : '${AppConfig.baseUrl}$coverRaw';
      } else if (coverRaw is List && coverRaw.isNotEmpty) {
        final img = coverRaw[0]['image'] as String?;
        if (img != null)
          coverUrl = img.startsWith('http') ? img : '${AppConfig.baseUrl}$img';
      }

      // Type IDs
      List<int> typeIds = [];
      final typeRaw = data['type'];
      if (typeRaw is List) {
        typeIds = typeRaw.map<int>((t) {
          if (t is int) return t;
          if (t is Map) return t['id'] as int;
          return t as int;
        }).toList();
      }

      // Countries
      List<String> countries = [];
      if (data['countries'] is List) {
        countries = (data['countries'] as List).cast<String>();
      }

      setState(() {
        _nameController.text = localizedText(
          data['principalName'] ?? data['name'] ?? '',
        );
        _descriptionHtml = descHtml;
        _urlController.text = data['url'] ?? '';
        _contactNameController.text = data['contactName'] ?? '';
        _contactMailController.text = data['contactMail'] ?? '';
        _existingLogoUrl = logoUrl;
        _existingCoverUrl = coverUrl;
        _selectedTypeIds = typeIds;
        _isGlobal = data['is_global'] ?? true;
        _selectedCountryCodes = countries;
      });
    } catch (e) {
      if (mounted) setState(() => _loadFailed = true);
      debugPrint('Organization data unavailable: ${e.runtimeType}');
    } finally {
      if (mounted) setState(() => _isLoadingData = false);
    }
  }

  Future<String?> _buildDescription() async {
    final html = _descriptionHtml;
    if (html.isEmpty) return null;
    final map = Map<String, dynamic>.from(_descriptionTranslations);
    map['default'] = html;
    return jsonEncode(map);
  }

  Future<void> _pickImage(bool isLogo) async {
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

    if (source != null && mounted) {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        final compressed = await compressImageIfNeeded(File(pickedFile.path));
        if (!mounted) return;
        setState(() {
          if (isLogo) {
            _logoImage = compressed;
          } else {
            _coverImage = compressed;
          }
        });
      }
    }
  }

  Future<void> _showTypesDialog() async {
    final tempSelected = List<int>.from(_selectedTypeIds);

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.organizationType),
          content: SizedBox(
            width: double.maxFinite,
            child: _organizationTypes.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: _organizationTypes.length,
                    itemBuilder: (context, index) {
                      final type = _organizationTypes[index];
                      final id = type['id'] as int;
                      final label =
                          type['type']?.toString() ??
                          type['name']?.toString() ??
                          id.toString();
                      return CheckboxListTile(
                        title: Text(label),
                        value: tempSelected.contains(id),
                        onChanged: (checked) {
                          setDialogState(() {
                            if (checked == true) {
                              tempSelected.add(id);
                            } else {
                              tempSelected.remove(id);
                            }
                          });
                        },
                        activeColor: Colors.blue,
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedTypeIds = tempSelected;
                  _serverErrors.remove('type');
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.accept),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_isSubmitting || _loadFailed) return;
    _serverErrors.clear();
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      await Scrollable.ensureVisible(
        errors.first.context,
        alignment: .15,
        duration: const Duration(milliseconds: 220),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final description = await _buildDescription();
      final bool success;

      if (_isEditMode) {
        success = await _organizationService.updateOrganization(
          organizationId: widget.organizationId!,
          principalName: _nameController.text.trim(),
          description: description,
          url: _urlController.text.trim(),
          contactName: null,
          contactMail: _contactMailController.text.trim(),
          typeIds: _selectedTypeIds,
          isGlobal: _isGlobal,
          countries: _isGlobal ? null : _selectedCountryCodes,
          logo: _logoImage,
          cover: _coverImage,
        );
      } else {
        success = await _organizationService.createOrganization(
          principalName: _nameController.text.trim(),
          description: description,
          url: _urlController.text.trim(),
          contactName: null,
          contactMail: _contactMailController.text.trim(),
          typeIds: _selectedTypeIds,
          isGlobal: _isGlobal,
          countries: _isGlobal ? null : _selectedCountryCodes,
          logo: _logoImage,
          cover: _coverImage,
        );
      }

      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode ? l10n.organizationUpdated : l10n.organizationCreated,
            ),
          ),
        );
        Navigator.pop(context, true);
      } else {
        setState(
          () => _serverErrors = Map.of(_organizationService.lastFieldErrors),
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          final invalid = _formKey.currentState?.validateGranularly();
          if (invalid?.isNotEmpty == true)
            Scrollable.ensureVisible(
              invalid!.first.context,
              alignment: .15,
              duration: const Duration(milliseconds: 220),
            );
        });
        final serverMsg = _organizationService.lastError;
        final fallback = _isEditMode
            ? l10n.organizationUpdateError
            : l10n.organizationCreateError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(serverMsg ?? fallback),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String? _descriptionError(String? value) {
    if (_serverErrors['description'] != null)
      return _serverErrors['description'];
    final text = (value ?? '')
        .replaceAll(
          RegExp(r'<[^>]*>|&nbsp;|&#160;|&#xA0;|[\u200B-\u200D\uFEFF]'),
          ' ',
        )
        .trim();
    return text.isEmpty
        ? AppLocalizations.of(context)!.orgDescriptionRequired
        : null;
  }

  Widget _imageArea(bool logo) {
    final l = AppLocalizations.of(context)!;
    final file = logo ? _logoImage : _coverImage;
    final url = logo ? _existingLogoUrl : _existingCoverUrl;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          logo ? l.organizationProfileImage : l.organizationCoverImage,
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 92,
          width: logo ? 104 : double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child: Material(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _isSubmitting ? null : () => _pickImage(logo),
                    borderRadius: BorderRadius.circular(16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: EdgeInsets.all(logo ? 8 : 0),
                        child: file != null
                            ? Image.file(
                                file,
                                fit: logo ? BoxFit.contain : BoxFit.cover,
                              )
                            : url != null
                            ? CachedNetworkImage(
                                imageUrl: url,
                                fit: logo ? BoxFit.contain : BoxFit.cover,
                                errorWidget: (_, _, _) => Icon(
                                  logo
                                      ? AppIcons.organizations
                                      : AppIcons.image,
                                ),
                              )
                            : Icon(
                                logo ? AppIcons.organizations : AppIcons.image,
                                color: colors.onSurfaceVariant,
                                size: 32,
                              ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: IconButton.filled(
                  tooltip: l.imagePickerChooseGallery,
                  onPressed: _isSubmitting ? null : () => _pickImage(logo),
                  icon: const Icon(AppIcons.edit, size: 18),
                ),
              ),
              if (file != null)
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton.filledTonal(
                    tooltip: l.orgImageDiscard,
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() {
                            if (logo) {
                              _logoImage = null;
                            } else {
                              _coverImage = null;
                            }
                          }),
                    icon: const Icon(AppIcons.close, size: 18),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final validTypeIds = _organizationTypes
        .map((type) => type['id'])
        .whereType<int>()
        .toSet();
    return Scaffold(
      backgroundColor: ObservationSurfaces.background(context),
      appBar: AppBar(
        title: Text(
          _isEditMode ? l.editOrganizationTitle : l.createOrganizationTitle,
        ),
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : _loadFailed
          ? Center(
              child: TextButton(
                onPressed: _loadOrganizationData,
                child: Text(l.retry),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: SingleChildScrollView(
                      padding: const ScreenInsets.all(16),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _imageArea(true),
                              const SizedBox(width: 16),
                              Expanded(child: _imageArea(false)),
                            ],
                          ),
                          const SizedBox(height: 18),
                          TextFormField(
                            controller: _nameController,
                            onChanged: (_) =>
                                _serverErrors.remove('principalName'),
                            maxLength: 50,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: '${l.organizationNameLabel} *',
                              hintText: l.organizationNameHint,
                            ),
                            validator: (value) =>
                                _serverErrors['principalName'] ??
                                (value == null || value.trim().isEmpty
                                    ? l.organizationNameRequired
                                    : null),
                          ),
                          const SizedBox(height: 12),
                          FormField<String>(
                            initialValue: _descriptionHtml,
                            validator: _descriptionError,
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '${l.organizationBiographyLabel} *',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                HtmlRichEditor(
                                  key: _editorKey,
                                  initialValue: _descriptionHtml,
                                  minHeight: 92,
                                  onChanged: (value) {
                                    _descriptionHtml = value;
                                    _serverErrors.remove('description');
                                    field.didChange(value);
                                  },
                                ),
                                if (field.hasError)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _urlController,
                            onChanged: (_) => _serverErrors.remove('url'),
                            maxLength: 50,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: 'URL',
                              hintText: 'https://',
                              helperText: l.orgContactPublic,
                              prefixIcon: const Icon(AppIcons.link),
                            ),
                            validator: (value) {
                              if (_serverErrors['url'] != null)
                                return _serverErrors['url'];
                              if (value == null || value.trim().isEmpty)
                                return null;
                              final uri = Uri.tryParse(value.trim());
                              return uri == null ||
                                      !['http', 'https'].contains(uri.scheme) ||
                                      uri.host.isEmpty
                                  ? l.orgInvalidUrl
                                  : null;
                            },
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _contactMailController,
                            onChanged: (_) =>
                                _serverErrors.remove('contactMail'),
                            maxLength: 50,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: l.emailFieldLabel,
                              helperText: l.orgContactPublic,
                              prefixIcon: const Icon(AppIcons.email),
                            ),
                            validator: (value) =>
                                _serverErrors['contactMail'] ??
                                (value == null ||
                                        value.trim().isEmpty ||
                                        RegExp(
                                          r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                        ).hasMatch(value.trim())
                                    ? null
                                    : l.orgInvalidEmail),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _contactNameController,
                            enabled: false,
                            decoration: InputDecoration(
                              labelText: l.orgContactName,
                              helperText: l.orgPrivateContactUnavailable,
                              helperMaxLines: 3,
                              prefixIcon: const Icon(AppIcons.privateProject),
                            ),
                          ),
                          const SizedBox(height: 16),
                          FormField<List<int>>(
                            validator: (_) =>
                                _serverErrors['type'] ??
                                (_selectedTypeIds.isEmpty ||
                                        !_selectedTypeIds.every(
                                          validTypeIds.contains,
                                        )
                                    ? l.orgTypeRequired
                                    : null),
                            builder: (field) => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  '${l.organizationType} *',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: _organizationTypes.isEmpty
                                      ? _loadTypes
                                      : _showTypesDialog,
                                  icon: Icon(
                                    _organizationTypes.isEmpty
                                        ? AppIcons.refresh
                                        : AppIcons.add,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _organizationTypes.isEmpty
                                        ? l.orgTypesUnavailable
                                        : l.organizationType,
                                  ),
                                ),
                                if (_selectedTypeIds.isNotEmpty)
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      for (final id in _selectedTypeIds)
                                        InputChip(
                                          label: Text(
                                            _organizationTypes
                                                    .where(
                                                      (type) =>
                                                          type['id'] == id,
                                                    )
                                                    .map(
                                                      (type) => localizedText(
                                                        type['type'] ??
                                                            type['name'],
                                                      ),
                                                    )
                                                    .firstOrNull ??
                                                '$id',
                                          ),
                                          onDeleted: () => setState(
                                            () => _selectedTypeIds.remove(id),
                                          ),
                                        ),
                                    ],
                                  ),
                                if (field.hasError)
                                  Text(
                                    field.errorText!,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(height: 28),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l.globalLabel),
                            subtitle: Text(l.orgGlobalHelp),
                            value: _isGlobal,
                            onChanged: (value) => setState(() {
                              _isGlobal = value;
                              if (value) _selectedCountryCodes.clear();
                            }),
                          ),
                          if (!_isGlobal)
                            FormField<List<String>>(
                              validator: (_) =>
                                  _serverErrors['countries'] ??
                                  (_selectedCountryCodes.isEmpty
                                      ? l.orgCountriesRequired
                                      : null),
                              builder: (field) => Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => showCountryPicker(
                                      context: context,
                                      showPhoneCode: false,
                                      onSelect: (country) => setState(() {
                                        if (!_selectedCountryCodes.contains(
                                          country.countryCode,
                                        ))
                                          _selectedCountryCodes.add(
                                            country.countryCode,
                                          );
                                      }),
                                    ),
                                    icon: const Icon(AppIcons.addLocation),
                                    label: Text(l.addCountry),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      for (final code in _selectedCountryCodes)
                                        InputChip(
                                          label: Text(
                                            CountryParser.parseCountryCode(
                                              code,
                                            ).name,
                                          ),
                                          onDeleted: () => setState(
                                            () => _selectedCountryCodes.remove(
                                              code,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (field.hasError)
                                    Text(
                                      field.errorText!,
                                      style: TextStyle(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.error,
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const ScreenInsets.fromLTRB(16, 10, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSubmitting ? null : _submit,
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                _isEditMode
                                    ? l.save
                                    : l.createOrganizationTitle,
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
