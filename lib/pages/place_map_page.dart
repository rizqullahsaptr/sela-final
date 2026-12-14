import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/malang_map.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/place_card.dart';

class PlaceMapPage extends StatefulWidget {
  const PlaceMapPage({
    super.key,
    required this.places,
    required this.filters,
    required this.onOpenPlace,
    required this.onBrowse,
    required this.selectedArea,
    required this.onAreaSelected,
    this.loading = false,
    this.catalogError,
  });

  final List<Place> places;
  final Widget filters;
  final ValueChanged<Place> onOpenPlace;
  final VoidCallback onBrowse;
  final String selectedArea;
  final ValueChanged<String> onAreaSelected;
  final bool loading;
  final String? catalogError;

  @override
  State<PlaceMapPage> createState() => _PlaceMapPageState();
}

class _PlaceMapPageState extends State<PlaceMapPage> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) {
    final markers = [
      for (final place in widget.places)
        if (malangMapPosition(place.coordinates) case final point?)
          (place: place, position: point),
    ];
    final selected = markers
        .where((marker) => marker.place.id == _selectedId)
        .firstOrNull;
    final results = <_MapMarker>[
      ?selected,
      ...markers.where((marker) => marker != selected),
    ];
    final withoutPin = widget.places.length - markers.length;
    final area = widget.selectedArea;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(15, 14, 15, 24),
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      Semantics(
                        header: true,
                        child: const Text(
                          'Peta tempat belajar',
                          style: AppText.title,
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      widget.filters,
                      if (!widget.loading && widget.catalogError == null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpace.sm,
                          ),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              area.isEmpty
                                  ? '${markers.length} lokasi di peta'
                                  : '${markers.length} lokasi di peta · $area',
                              style: AppText.label.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: AppSpace.sm),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.warmSurface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.warmBorder),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: AspectRatio(
                            aspectRatio: malangMapSize.aspectRatio,
                            child: LayoutBuilder(
                              builder: (_, constraints) => _MapViewport(
                                key: ValueKey((
                                  constraints.biggest,
                                  Object.hashAll(
                                    markers.map(
                                      (marker) =>
                                          (marker.place.id, marker.position),
                                    ),
                                  ),
                                )),
                                size: constraints.biggest,
                                markers: markers,
                                selected: selected,
                                onSelected: (id) =>
                                    setState(() => _selectedId = id),
                                onAreaSelected: widget.onAreaSelected,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      const Text(malangMapCredit, style: AppText.caption),
                      const SizedBox(height: AppSpace.md),
                      if (widget.loading)
                        const Text(
                          'Sedang memuat katalog…',
                          style: AppText.bodyMuted,
                        )
                      else if (widget.catalogError != null)
                        const Text(
                          'Katalog peta belum bisa dimuat.',
                          style: AppText.bodyMuted,
                        )
                      else if (markers.isEmpty)
                        const Text(
                          'Belum ada pin untuk filter ini.',
                          style: AppText.bodyMuted,
                        )
                      else ...[
                        const Text(
                          'Daftar lokasi',
                          style: AppText.sectionTitle,
                        ),
                        const SizedBox(height: AppSpace.xs),
                        const Text(
                          'Ketuk pin untuk menyorot tempat. Ketuk nama untuk melihat detail.',
                          style: AppText.bodyMuted,
                        ),
                        const SizedBox(height: AppSpace.sm),
                      ],
                      if (withoutPin > 0 &&
                          !widget.loading &&
                          widget.catalogError == null)
                        Text(
                          '$withoutPin tempat di katalog belum punya titik peta.',
                          style: AppText.caption,
                        ),
                      if (markers.isEmpty && !widget.loading)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: widget.onBrowse,
                            child: const Text('Buka di Jelajah'),
                          ),
                        ),
                    ],
                  ),
                  if (!widget.loading && widget.catalogError == null)
                    SliverList.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final marker = results[index];
                        final place = marker.place;
                        final isSelected = marker == selected;
                        return Material(
                          type: MaterialType.transparency,
                          child: ListTile(
                            key: ValueKey('map-result-${place.id}'),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                            ),
                            shape: const Border(
                              bottom: BorderSide(color: AppColors.border),
                            ),
                            selected: isSelected,
                            selectedTileColor: AppColors.primarySoft,
                            leading: PlaceImage(
                              place: place,
                              width: 44,
                              height: 44,
                              borderRadius: AppRadius.input,
                            ),
                            title: Text(place.name, style: AppText.cardTitle),
                            subtitle: Text(
                              isSelected
                                  ? '${place.area} · Pin dipilih'
                                  : place.area,
                              style: AppText.caption,
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () => widget.onOpenPlace(place),
                          ),
                        );
                      },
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

typedef _MapMarker = ({Place place, Offset position});

class _MapViewport extends StatefulWidget {
  const _MapViewport({
    super.key,
    required this.size,
    required this.markers,
    required this.selected,
    required this.onSelected,
    required this.onAreaSelected,
  });

  final Size size;
  final List<_MapMarker> markers;
  final _MapMarker? selected;
  final ValueChanged<String> onSelected;
  final ValueChanged<String> onAreaSelected;

  @override
  State<_MapViewport> createState() => _MapViewportState();
}

class _MapViewportState extends State<_MapViewport> {
  static const _pinTarget = 44.0;
  static const _maximumZoom = 8.0;
  final _camera = TransformationController();

  Offset _point(_MapMarker marker) => Offset(
    marker.position.dx * widget.size.width,
    marker.position.dy * widget.size.height,
  );

  @override
  void initState() {
    super.initState();
    if (widget.markers.isEmpty) return;

    final first = _point(widget.markers.first);
    final bounds = widget.markers.fold(Rect.fromPoints(first, first), (
      bounds,
      marker,
    ) {
      final point = _point(marker);
      return bounds.expandToInclude(Rect.fromPoints(point, point));
    });
    final Size(:width, :height) = widget.size;
    final scale = math
        .min(
          (width - _pinTarget * 2) / math.max(bounds.width, 1),
          (height - _pinTarget * 2) / math.max(bounds.height, 1),
        )
        .clamp(1.0, 6.0);
    final dx = (width / 2 - bounds.center.dx * scale).clamp(
      width * (1 - scale),
      0.0,
    );
    final dy = (height / 2 - bounds.center.dy * scale).clamp(
      height * (1 - scale),
      0.0,
    );
    _camera.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  Future<void> _selectCluster(List<_MapMarker> markers) async {
    final areaCounts = <String, int>{};
    for (final marker in markers) {
      areaCounts.update(
        marker.place.area,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final mixedAreas = areaCounts.length > 1;
    final areas = areaCounts.keys.toList()..sort();
    final selection = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.55,
        child: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mixedAreas ? 'Pilih kawasan' : 'Pilih tempat',
                      style: AppText.sectionTitle,
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      mixedAreas
                          ? '${markers.length} lokasi berdekatan di ${areas.length} kawasan'
                          : '${markers.length} lokasi di ${areas.single}',
                      style: AppText.bodyMuted,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    if (mixedAreas)
                      for (final area in areas)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(area),
                          subtitle: Text(
                            '${areaCounts[area]} lokasi di pin ini',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.pop(context, area),
                        )
                    else
                      for (final marker in markers)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(marker.place.name),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.pop(context, marker.place.id),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selection == null) return;
    if (mixedAreas) {
      widget.onAreaSelected(selection);
    } else {
      widget.onSelected(selection);
    }
  }

  List<List<_MapMarker>> _groups(double scale) {
    final groups = <List<_MapMarker>>[];
    for (final marker in widget.markers) {
      final center = _point(marker);
      final neighbor = groups
          .where(
            (group) =>
                (_point(group.first) - center).distance * scale < _pinTarget,
          )
          .firstOrNull;
      if (neighbor == null) {
        groups.add([marker]);
      } else {
        neighbor.add(marker);
      }
    }
    return groups;
  }

  Widget _pin(List<_MapMarker> group, {required bool selected}) {
    final place = group.first.place;
    final cluster = group.length > 1;
    return Semantics(
      selected: selected,
      child: IconButton(
        tooltip: cluster
            ? 'Pilih dari ${group.length} lokasi'
            : 'Pilih ${place.name}',
        style: IconButton.styleFrom(
          fixedSize: const Size.square(_pinTarget),
          padding: EdgeInsets.zero,
        ),
        onPressed: cluster
            ? () => _selectCluster(group)
            : () => widget.onSelected(place.id),
        icon: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.ink : AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x6030221C), blurRadius: 6),
            ],
          ),
          child: SizedBox.square(
            dimension: cluster || selected ? 29 : 23,
            child: cluster
                ? Center(
                    child: Text(
                      '${group.length}',
                      style: AppText.label.copyWith(color: Colors.white),
                    ),
                  )
                : Icon(
                    place.facilities.contains('kopi')
                        ? Icons.local_cafe_outlined
                        : Icons.place_outlined,
                    size: selected ? 16 : 14,
                    color: Colors.white,
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return InteractiveViewer(
      transformationController: _camera,
      minScale: 1,
      maxScale: _maximumZoom,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            malangMapAsset,
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
          ListenableBuilder(
            listenable: _camera,
            builder: (_, _) {
              final scale = _camera.value.getMaxScaleOnAxis();
              return Stack(
                children: [
                  for (final group in _groups(scale))
                    Positioned.fromRect(
                      rect: Rect.fromCenter(
                        center: _point(group.first),
                        width: _pinTarget,
                        height: _pinTarget,
                      ),
                      child: Transform.scale(
                        // Keep touch targets at 44 dp as the map zooms.
                        scale: 1 / scale,
                        child: _pin(group, selected: group.contains(selected)),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
