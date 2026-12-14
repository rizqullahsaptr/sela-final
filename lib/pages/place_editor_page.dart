import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/place_photo_repository.dart';
import '../data/study_planner.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/place_card.dart';
import '../widgets/google_place_photo.dart';
import '../widgets/place_links.dart';

class PlaceEditorPage extends StatefulWidget {
  const PlaceEditorPage({super.key, this.place, this.catalog = const []});

  final Place? place;
  final List<Place> catalog;

  @override
  State<PlaceEditorPage> createState() => _PlaceEditorPageState();
}

class _PlaceEditorPageState extends State<PlaceEditorPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.place?.name);
  late final _area = TextEditingController(text: widget.place?.area);
  late final _hours = TextEditingController(text: widget.place?.openingHours);
  late final _price = TextEditingController(
    text: widget.place?.priceMin.toString(),
  );
  late final _note = TextEditingController(text: widget.place?.description);
  late final _modes = {...?widget.place?.studyModes};
  late final _facilities = {...?widget.place?.facilities};
  late PersonalPlaceCategory? _category = widget.place?.personalCategory;
  late String _googlePlaceId = widget.place?.googlePlaceId ?? '';
  PlacePhoto? _wikimediaPhoto;
  bool _useIllustration = false;
  String? _photoStatus;
  bool _findingPhoto = false;
  int _photoRequest = 0;

  @override
  void dispose() {
    for (final controller in [_name, _area, _hours, _price, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _required(String? input) =>
      input == null || input.trim().isEmpty ? 'Wajib diisi.' : null;

  void _onLocationChanged(String _) => setState(() {
    _photoRequest++;
    _findingPhoto = false;
    _googlePlaceId = '';
    _wikimediaPhoto = null;
    _useIllustration = false;
    _photoStatus = null;
  });

  Future<void> _findPhoto(StudyPlanner planner) async {
    final name = _name.text.trim();
    final area = _area.text.trim();
    final request = ++_photoRequest;
    FocusScope.of(context).unfocus();
    setState(() {
      _findingPhoto = true;
      _photoStatus = null;
    });
    final result = await planner.photoRepository.search(name, area);
    if (!mounted || request != _photoRequest) return;
    final photo = result.photo;
    setState(() {
      _findingPhoto = false;
      _wikimediaPhoto = photo;
      _googlePlaceId = '';
      _useIllustration = photo == null;
      _photoStatus = switch (result.status) {
        'found' => null,
        'missing' => 'Foto tempat belum ditemukan. Ilustrasi sesuai jenis tempat ditampilkan.',
        _ => 'Pencarian foto sedang tidak tersedia. Ilustrasi sesuai jenis tempat ditampilkan.',
      };
    });
  }

  Map<String, dynamic> _photoFields(StudyPlanner planner) {
    final name = _name.text.trim();
    final area = _area.text.trim();
    bool sameLocation(Place place) =>
        place.name.toLowerCase() == name.toLowerCase() &&
        place.area.toLowerCase() == area.toLowerCase();
    final matches = planner
        .savedCatalog(widget.catalog)
        .where((place) => place.isPublished && sameLocation(place))
        .toList();
    final previous = widget.place;
    final matched = matches.length == 1
        ? matches.single
        : previous != null && sameLocation(previous)
        ? previous
        : null;
    final photo =
        !_useIllustration &&
            matched != null &&
            !matched.imageIllustrative &&
            (matched.imageAsset.isNotEmpty || matched.photoImageUrl.isNotEmpty)
        ? matched
        : null;
    return {
      'name': name,
      'area': area,
      'personalCategory': _category?.name,
      'googlePlaceId': _googlePlaceId,
      'illustrationAsset': _category?.illustrationAsset,
      if (_wikimediaPhoto case final wikimedia?) ...{
        'imageCredit': wikimedia.credit,
        'photoPageUrl': wikimedia.sourceUrl,
        'photoImageUrl': wikimedia.imageUrl,
        'photoLicenseUrl': wikimedia.licenseUrl,
      } else if (photo != null) ...{
        'imageAsset': photo.imageAsset,
        'imageCredit': photo.imageCredit,
        'photoPageUrl': photo.photoPageUrl,
        'photoImageUrl': photo.photoImageUrl,
        'photoLicenseUrl': photo.photoLicenseUrl,
      },
      if (name.isNotEmpty && area.isNotEmpty)
        'mapsUrl': Uri.https('www.google.com', '/maps/search/', {
          'api': '1',
          'query': '$name, $area, Malang',
        }).toString(),
    };
  }

  Future<void> _save(StudyPlanner planner) async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final price = int.parse(_price.text.trim());
    try {
      await planner.savePlace({
        'id':
            widget.place?.id ??
            'pribadi-${DateTime.now().microsecondsSinceEpoch}',
        ..._photoFields(planner),
        'openingHours': _hours.text.trim(),
        'description': _note.text.trim(),
        'priceMin': price,
        'priceMax': price,
        'studyModes': _modes.map((mode) => mode.jsonValue).toList(),
        'facilities': _facilities.toList(),
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tempat pribadi disimpan.')));
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message ?? 'Tempat gagal disimpan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final planner = PlannerScope.of(context);
    final preview = Place.fromJson(_photoFields(planner));
    final fallbackImage = PlaceImage(
      place: preview,
      height: 132,
      width: double.infinity,
    );
    final title = widget.place == null
        ? 'Tambah tempat pribadi'
        : 'Edit tempat pribadi';
    final padding = MediaQuery.sizeOf(context).width >= 720
        ? AppSpace.xxl
        : AppSpace.lg;

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: AppText.label.copyWith(fontSize: 16)),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Form(
              key: _form,
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  padding,
                  AppSpace.md,
                  padding,
                  AppSpace.xxl,
                ),
                children: [
                  const Text(
                    'Tempat pribadi ikut muncul dalam pencarian dan filter.',
                    style: AppText.bodyMuted,
                  ),
                  const SizedBox(height: AppSpace.xl),
                  TextFormField(
                    controller: _name,
                    onChanged: _onLocationChanged,
                    validator: _required,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama tempat',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  TextFormField(
                    controller: _area,
                    onChanged: _onLocationChanged,
                    validator: _required,
                    maxLength: 80,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Area',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  Theme(
                    data: Theme.of(context)
                        .copyWith(focusColor: AppColors.primarySoft),
                    child: ButtonTheme(
                      alignedDropdown: true,
                      child: DropdownButtonFormField<PersonalPlaceCategory>(
                        initialValue: _category,
                        isExpanded: true,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                        dropdownColor: AppColors.surface,
                        menuMaxHeight: 340,
                        elevation: 4,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Jenis tempat',
                        ),
                        items: [
                          for (final category in PersonalPlaceCategory.values)
                            DropdownMenuItem(
                              value: category,
                              child: Text(category.label),
                            ),
                        ],
                        onChanged: (category) =>
                            setState(() => _category = category),
                        validator: (category) =>
                            category == null ? 'Pilih jenis tempat.' : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  if (_googlePlaceId.isNotEmpty)
                    SavedGooglePlacePhoto(
                      id: _googlePlaceId,
                      repository: planner.photoRepository,
                      height: 132,
                      fallback: fallbackImage,
                    )
                  else if (preview.hasPhoto) ...[
                    fallbackImage,
                    if (preview.imageCredit.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.xs),
                        child: Text(
                          preview.imageCredit,
                          style: AppText.caption,
                        ),
                      ),
                    if (preview.photoLicenseUrl.isNotEmpty)
                      Wrap(
                        children: [
                          TextButton(
                            onPressed: () =>
                                openPlaceLink(context, preview.photoPageUrl),
                            child: const Text('Sumber foto'),
                          ),
                          TextButton(
                            onPressed: () =>
                                openPlaceLink(context, preview.photoLicenseUrl),
                            child: const Text('Lisensi'),
                          ),
                        ],
                      ),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed:
                          preview.mapsUrl.isEmpty ||
                              _category == null ||
                              _findingPhoto
                          ? null
                          : () => _findPhoto(planner),
                      icon: const Icon(Icons.search_rounded),
                      label: Text(
                        _findingPhoto ? 'Mencari foto…' : 'Cari foto tempat',
                      ),
                    ),
                  ),
                  if (_photoStatus case final status?)
                    Semantics(
                      liveRegion: true,
                      child: Text(status, style: AppText.caption),
                    ),
                  const SizedBox(height: AppSpace.md),
                  TextFormField(
                    controller: _hours,
                    maxLength: 100,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Jam buka (opsional)',
                      hintText: 'Contoh 08.00–17.00',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpace.md),
                  TextFormField(
                    controller: _price,
                    maxLength: 9,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (input) =>
                        int.tryParse(input?.trim() ?? '') == null
                        ? 'Isi biaya dalam rupiah.'
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Perkiraan biaya',
                      helperText: 'Isi 0 untuk tempat gratis.',
                      prefixText: 'Rp ',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  const Text('Kebutuhan belajar', style: AppText.label),
                  const SizedBox(height: AppSpace.sm),
                  StudyModeChips(
                    selected: _modes,
                    onToggle: (mode) => setState(() {
                      if (!_modes.remove(mode)) _modes.add(mode);
                    }),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  const Text('Fasilitas', style: AppText.label),
                  const SizedBox(height: AppSpace.sm),
                  FacilityChips(
                    selected: _facilities,
                    onToggle: (id) => setState(() {
                      if (!_facilities.remove(id)) _facilities.add(id);
                    }),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  TextFormField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 300,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (opsional)',
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  FilledButton(
                    onPressed: planner.busy || _findingPhoto
                        ? null
                        : () => _save(planner),
                    child: const Text('Simpan tempat pribadi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
