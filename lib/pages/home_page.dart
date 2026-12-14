import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/account_session.dart';
import '../data/place_repository.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/place_card.dart';
import '../widgets/search_field.dart';
import '../widgets/sela_navigation.dart';
import 'place_detail_page.dart';
import 'place_map_page.dart';
import 'places_page.dart';
import 'profile_page.dart';
import 'saved_places_page.dart';

const _homeHighlights = [
  'malang-titikkoma',
  'malang-uin-library',
  'malang-tuku',
];
const _homeShowcaseImages = {
  'malang-ejsc',
  'malang-athome',
  'malang-titikkoma',
  'malang-tuku',
};

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.places,
    required this.dataNote,
    this.archives = const [],
    this.archiveNote,
    this.loading = false,
    this.catalogError,
    this.onReload,
  });

  final List<Place> places;
  final String dataNote;
  final List<Place> archives;
  final String? archiveNote;
  final bool loading;
  final String? catalogError;
  final VoidCallback? onReload;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _search = TextEditingController();
  SelaTab _tab = SelaTab.home;
  PlaceCategoryFilter _filter = PlaceCategoryFilter.all;
  String _area = '';
  bool _focusSearch = false;
  int _areaRevision = 0;

  String get _selectedArea =>
      widget.places.any((place) => place.area == _area) ? _area : '';

  PlaceQuery get _homeQuery =>
      PlaceQuery(area: _selectedArea).withCategory(_filter);

  PlaceQuery get _searchQuery =>
      _homeQuery.copyWith(keyword: _search.text.trim());

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _navigate(SelaTab tab, {bool focusSearch = false}) {
    if (tab == _tab && !focusSearch) return;
    setState(() {
      _tab = tab;
      _focusSearch = focusSearch;
    });
  }

  void _selectArea(String area) => setState(() {
    _area = area;
    _areaRevision++;
  });

  void _openDetail(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PlaceDetailPage(place: place, dataNote: widget.dataNote),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfilePage(places: widget.places),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = [...widget.archives, ...widget.places];
    final account = AccountScope.maybeOf(context)?.account;

    return PopScope<void>(
      canPop: _tab == SelaTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != SelaTab.home) _navigate(SelaTab.home);
      },
      child: Scaffold(
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: ColoredBox(
            color: AppColors.header,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  SelaHeader(
                    areas: catalogAreas(widget.places),
                    selectedArea: _selectedArea,
                    onAreaSelected: _selectArea,
                    onReminders: () => _navigate(SelaTab.reminders),
                    onProfile: _openProfile,
                    profileInitial: account?.name.characters.first
                        .toUpperCase(),
                  ),
                  Expanded(
                    child: ColoredBox(
                      color: AppColors.background,
                      child: switch (_tab) {
                        SelaTab.home => _buildHome(context),
                        SelaTab.explore => PlacesPage(
                          key: ValueKey((_areaRevision, _search.text)),
                          places: widget.places,
                          dataNote: widget.dataNote,
                          initialQuery: _searchQuery,
                          embedded: true,
                          autofocusSearch: _focusSearch,
                          onAreaChanged: (area) => setState(() => _area = area),
                          onCategoryChanged: (filter) =>
                              setState(() => _filter = filter),
                          loading: widget.loading,
                          catalogError: widget.catalogError,
                          onReload: widget.onReload,
                        ),
                        SelaTab.saved || SelaTab.reminders => SavedPlacesPage(
                          key: ValueKey(_tab),
                          examples: catalog,
                          dataNote: widget.archiveNote ?? widget.dataNote,
                          onBrowse: () => _navigate(SelaTab.explore),
                          remindersOnly: _tab == SelaTab.reminders,
                        ),
                        SelaTab.map => PlaceMapPage(
                          key: ValueKey((_selectedArea, _filter)),
                          places: _homeQuery.apply(widget.places),
                          selectedArea: _selectedArea,
                          onAreaSelected: _selectArea,
                          filters: PlaceCategoryChips(
                            selected: _filter,
                            onSelected: (filter) =>
                                setState(() => _filter = filter),
                          ),
                          loading: widget.loading,
                          catalogError: widget.catalogError,
                          onOpenPlace: _openDetail,
                          onBrowse: () => _navigate(SelaTab.explore),
                        ),
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SelaDock(tab: _tab, onSelected: _navigate),
      ),
    );
  }

  Widget _buildHome(BuildContext context) {
    final places = _searchQuery.apply(widget.places);
    final account = AccountScope.maybeOf(context)?.account;
    if (places.any((place) => place.publicRating != null)) {
      places.sort(_comparePublicRatings);
    }
    final featured = places.take(2).toList(growable: false);
    final otherPlaces = places.skip(2).toList(growable: false);
    final otherById = {for (final place in otherPlaces) place.id: place};
    final suggestions =
        _selectedArea.isEmpty &&
            _filter == PlaceCategoryFilter.all &&
            _search.text.trim().isEmpty
        ? [
            for (final id in _homeHighlights) ?otherById[id],
            ...otherPlaces.where(
              (place) => !_homeHighlights.contains(place.id),
            ),
          ]
        : otherPlaces;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: CustomScrollView(
          key: PageStorageKey(('beranda-sela', _areaRevision)),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(17, 8, 17, AppSpace.xl),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpace.lg),
                        child: _HomeGreeting(name: account?.name),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: SearchField(
                              controller: _search,
                              hintText: 'Cari tempat atau kawasan',
                              pill: true,
                              onChanged: (_) => setState(() {}),
                              onSubmitted: (_) => _navigate(SelaTab.explore),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          IconButton(
                            tooltip: 'Filter tempat',
                            onPressed: () => _navigate(SelaTab.explore),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(48, 48),
                              backgroundColor: AppColors.surface,
                              side: const BorderSide(
                                color: AppColors.warmBorder,
                              ),
                            ),
                            icon: const Icon(Icons.tune, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.md),
                      PlaceCategoryChips(
                        selected: _filter,
                        onSelected: (filter) =>
                            setState(() => _filter = filter),
                      ),
                      const SizedBox(height: AppSpace.lg),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tempat belajar',
                                  style: AppText.sectionTitle,
                                ),
                                if (!widget.loading &&
                                    widget.catalogError == null)
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      '${places.length} tempat ditemukan',
                                      style: AppText.caption,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          OutlinedButton(
                            onPressed: () => _navigate(SelaTab.explore),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.warmBorder,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.sm,
                              ),
                              minimumSize: const Size(44, 44),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              textStyle: AppText.caption.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Lihat semua'),
                                SizedBox(width: AppSpace.xs),
                                Icon(Icons.north_east, size: 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.sm),

                      if (widget.loading)
                        const LinearProgressIndicator(
                          semanticsLabel: 'Memuat tempat',
                        )
                      else if (widget.catalogError case final message?)
                        DataErrorView(
                          message: message,
                          onRetry: widget.onReload!,
                        )
                      else if (places.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpace.lg),
                          child: Text(
                            'Belum ada tempat yang cocok.',
                            style: AppText.bodyMuted,
                          ),
                        ),
                      if (featured.isNotEmpty)
                        FeaturedPlaceCards(
                          places: featured,
                          showcaseIds: _homeShowcaseImages,
                          onTap: _openDetail,
                        ),
                      if (suggestions.isNotEmpty) ...[
                        const SizedBox(height: 21),
                        const Text(
                          'Pilihan lainnya',
                          style: AppText.sectionTitle,
                        ),
                        const SizedBox(height: AppSpace.sm),
                      ],
                    ],
                  ),
                  SliverList.builder(
                    itemCount: suggestions.length,
                    itemBuilder: (_, index) {
                      final place = suggestions[index];
                      return PlaceCard(
                        place: place,
                        compact: true,
                        quickSave: true,
                        homeSummary: true,
                        showcaseImage: _homeShowcaseImages.contains(place.id),
                        onTap: () => _openDetail(place),
                      );
                    },
                  ),
                  if (places.isNotEmpty && widget.dataNote.isNotEmpty)
                    SliverToBoxAdapter(
                      child: DemoDataNote(note: widget.dataNote),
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

int _comparePublicRatings(Place first, Place second) {
  bool strong(Place place) =>
      (place.publicRating?.score ?? 0) >= 4.5 &&
      (place.publicRating?.count ?? 0) >= 50;
  final tier = (strong(second) ? 1 : 0) - (strong(first) ? 1 : 0);
  if (tier != 0) return tier;
  final score = (second.publicRating?.score ?? 0).compareTo(
    first.publicRating?.score ?? 0,
  );
  if (score != 0) return score;
  final count = (second.publicRating?.count ?? 0).compareTo(
    first.publicRating?.count ?? 0,
  );
  if (count != 0) return count;
  return first.name.compareTo(second.name);
}

class _HomeGreeting extends StatelessWidget {
  const _HomeGreeting({required this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final greeting = switch (DateTime.now().hour) {
      < 11 => 'Selamat pagi,',
      < 15 => 'Selamat siang,',
      < 18 => 'Selamat sore,',
      _ => 'Selamat malam,',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name != null)
          Text(
            greeting,
            style: AppText.sectionTitle.copyWith(color: AppColors.inkMuted),
          ),
        Text(
          name ?? 'Mau nugas\ndi mana?',
          style: AppText.title.copyWith(fontSize: 38, height: 1.05),
        ),
      ],
    );
  }
}
