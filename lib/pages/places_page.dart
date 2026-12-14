import 'package:flutter/material.dart';

import '../data/place_repository.dart';
import '../data/study_planner.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/place_card.dart';
import '../widgets/search_field.dart';
import 'place_detail_page.dart';
import 'place_editor_page.dart';

/// Halaman daftar tempat: pencarian, filter, pengurutan, dan hasil.
///
/// Keadaan filter disimpan pada State halaman ini sehingga tetap utuh ketika
/// pengguna membuka detail lalu kembali.
class PlacesPage extends StatefulWidget {
  const PlacesPage({
    super.key,
    required this.places,
    required this.dataNote,
    this.initialQuery = const PlaceQuery(),
    this.embedded = false,
    this.autofocusSearch = false,
    this.onAreaChanged,
    this.onCategoryChanged,
    this.loading = false,
    this.catalogError,
    this.onReload,
  });

  final List<Place> places;
  final String dataNote;
  final PlaceQuery initialQuery;
  final bool embedded;
  final bool autofocusSearch;
  final ValueChanged<String>? onAreaChanged;
  final ValueChanged<PlaceCategoryFilter>? onCategoryChanged;
  final bool loading;
  final String? catalogError;
  final VoidCallback? onReload;

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  late final TextEditingController _searchController;
  late PlaceQuery _query;
  bool _filtersExpanded = false;
  bool _reloadRequested = false;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _searchController = TextEditingController(text: _query.keyword);
    _filtersExpanded = _query.facilities.isNotEmpty;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _update(PlaceQuery next) => setState(() => _query = next);

  void _resetFilters() {
    _searchController.clear();
    _update(_query.cleared());
    widget.onAreaChanged?.call('');
    widget.onCategoryChanged?.call(PlaceCategoryFilter.all);
  }

  void _openDetail(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PlaceDetailPage(place: place, dataNote: widget.dataNote),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = PlannerScope.of(context);
    final catalog = planner.catalog(widget.places);
    final results = _query.apply(catalog);
    final personalCount = results
        .where((place) => planner.personalPlace(place.id) != null)
        .length;
    final areas = catalogAreas(widget.places);
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final padding = wide ? AppSpace.xxl : AppSpace.lg;
    final reloadStatus = widget.loading
        ? 'Sedang memuat katalog…'
        : switch (widget.catalogError) {
            final error? => 'Gagal memuat katalog. $error',
            null when _reloadRequested =>
              'Katalog berhasil dimuat ulang. ${widget.places.length} tempat tersedia.',
            null => null,
          };

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        titleSpacing: widget.embedded ? padding : 0,
        title: Text(
          widget.embedded ? 'Jelajah' : 'Daftar tempat',
          style: widget.embedded
              ? AppText.title
              : AppText.label.copyWith(fontSize: 16),
        ),
        actions: [
          IconButton(
            tooltip: 'Tambah tempat pribadi',
            icon: const Icon(Icons.add_location_alt_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlaceEditorPage(catalog: widget.places),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                padding,
                AppSpace.sm,
                padding,
                AppSpace.xxl,
              ),
              children: [
                SearchField(
                  controller: _searchController,
                  autofocus: widget.autofocusSearch,
                  hintText: 'Cari nama atau area',
                  pill: true,
                  onChanged: (value) =>
                      _update(_query.copyWith(keyword: value)),
                  onSubmitted: (value) =>
                      _update(_query.copyWith(keyword: value)),
                ),
                const SizedBox(height: AppSpace.md),
                if (areas.isNotEmpty) ...[
                  AreaPicker(
                    areas: areas,
                    selected: _query.area,
                    onSelected: (area) {
                      _update(_query.copyWith(area: area));
                      widget.onAreaChanged?.call(area);
                    },
                  ),
                  const SizedBox(height: AppSpace.xs),
                ],
                PlaceCategoryChips(
                  selected: _query.category,
                  onSelected: (category) {
                    _update(_query.withCategory(category));
                    widget.onCategoryChanged?.call(category);
                  },
                ),
                _FilterSummaryBar(
                  query: _query,
                  expanded: _filtersExpanded,
                  onToggleExpanded: () =>
                      setState(() => _filtersExpanded = !_filtersExpanded),
                  onReset: _query.hasFilters ? _resetFilters : null,
                ),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 180),
                  crossFadeState: _filtersExpanded
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  firstChild: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FacilityChips(
                          selected: _query.facilities,
                          onToggle: (id) => _update(_query.toggledFacility(id)),
                        ),
                      ],
                    ),
                  ),
                  secondChild: const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: AppSpace.sm),
                if (widget.onReload case final reload?) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: widget.loading
                          ? null
                          : () {
                              setState(() => _reloadRequested = true);
                              reload();
                            },
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Muat ulang katalog'),
                    ),
                  ),
                  if (reloadStatus != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        reloadStatus,
                        style: AppText.bodyMuted.copyWith(
                          color: !widget.loading && widget.catalogError != null
                              ? Theme.of(context).colorScheme.error
                              : null,
                        ),
                      ),
                    ),
                ],
                _ResultHeader(
                  count: results.length,
                  personalCount: personalCount,
                  sort: _query.sort,
                  onSortChanged: (sort) => _update(_query.copyWith(sort: sort)),
                ),
                const SizedBox(height: AppSpace.md),
                if (results.isEmpty &&
                    !widget.loading &&
                    widget.catalogError == null)
                  _EmptyResults(onReset: _resetFilters)
                else
                  for (final place in results)
                    PlaceCard(
                      place: place,
                      onTap: () => _openDetail(place),
                      showReason: place.isPublished,
                      mode: _query.modes.singleOrNull,
                      quickSave: true,
                    ),
                if (widget.dataNote.isNotEmpty &&
                    results.any(widget.places.contains)) ...[
                  const SizedBox(height: AppSpace.xl),
                  DemoDataNote(note: widget.dataNote, compact: true),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterSummaryBar extends StatelessWidget {
  const _FilterSummaryBar({
    required this.query,
    required this.expanded,
    required this.onToggleExpanded,
    required this.onReset,
  });

  final PlaceQuery query;
  final bool expanded;
  final VoidCallback onToggleExpanded;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      children: [
        TextButton.icon(
          onPressed: onToggleExpanded,
          icon: Icon(expanded ? Icons.tune : Icons.tune_outlined, size: 18),
          label: Text(
            query.facilities.isEmpty
                ? 'Fasilitas'
                : 'Fasilitas (${query.facilities.length})',
          ),
        ),
        if (onReset != null)
          TextButton.icon(
            onPressed: onReset,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Hapus filter'),
          ),
      ],
    );
  }
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader({
    required this.count,
    required this.personalCount,
    required this.sort,
    required this.onSortChanged,
  });

  final int count;
  final int personalCount;
  final PlaceSort sort;
  final ValueChanged<PlaceSort> onSortChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 0 ? 'Tidak ada hasil' : '$count tempat ditemukan',
                  style: AppText.label,
                ),
                if (personalCount > 0)
                  Text(
                    'Termasuk $personalCount tempat pribadi',
                    style: AppText.caption,
                  ),
              ],
            ),
          ),
        ),
        PopupMenuButton<PlaceSort>(
          tooltip: 'Urutkan hasil',
          initialValue: sort,
          onSelected: onSortChanged,
          itemBuilder: (context) => [
            for (final option in PlaceSort.values)
              PopupMenuItem<PlaceSort>(
                value: option,
                child: Row(
                  children: [
                    Icon(
                      option == sort ? Icons.check : Icons.sort,
                      size: 18,
                      color: option == sort
                          ? AppColors.primary
                          : AppColors.inkMuted,
                    ),
                    const SizedBox(width: AppSpace.md),
                    Text(option.label, style: AppText.bodyText),
                  ],
                ),
              ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swap_vert,
                  size: 16,
                  color: AppColors.inkMuted,
                ),
                const SizedBox(width: AppSpace.xs),
                Text(sort.label, style: AppText.label),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_outlined,
            size: 30,
            color: AppColors.inkMuted,
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            'Belum ada tempat yang cocok',
            style: AppText.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            'Coba kata kunci lain, kurangi fasilitas yang dipilih, atau hapus semua filter.',
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(onPressed: onReset, child: const Text('Hapus filter')),
        ],
      ),
    );
  }
}
