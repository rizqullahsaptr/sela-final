import 'dart:math' as math;

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/study_planner.dart';
import '../models/facility.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';

/// Foto lokasi untuk kartu dan detail, dengan ilustrasi lokal sebagai cadangan.
class PlaceImage extends StatelessWidget {
  const PlaceImage({
    super.key,
    required this.place,
    this.height,
    this.width,
    this.borderRadius = AppRadius.card,
    this.badgeAtTop = false,
    this.showcaseImage = false,
    this.showIllustrationBadge = true,
  });

  final Place place;
  final double? height;
  final double? width;
  final double borderRadius;
  final bool badgeAtTop;
  final bool showcaseImage;
  final bool showIllustrationBadge;

  Widget _placeholder({required bool unavailable}) {
    final compact = (height ?? 0) < 95;
    return Container(
      height: height,
      width: width,
      color: AppColors.imageFallback,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            unavailable
                ? Icons.image_not_supported_outlined
                : Icons.photo_outlined,
            color: AppColors.inkMuted,
            semanticLabel: compact && unavailable
                ? 'Foto belum tersedia'
                : null,
          ),
          if (!compact && unavailable)
            const Text('Foto belum tersedia', style: AppText.caption),
        ],
      ),
    );
  }

  Widget _illustrated(Widget image) {
    if (!showIllustrationBadge) return image;
    final compact = (height ?? 0) < 70;
    final inset = compact ? 2.0 : 6.0;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        image,
        Positioned(
          bottom: badgeAtTop ? null : inset,
          top: badgeAtTop ? inset : null,
          left: inset,
          right: inset,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 3 : 6,
                    vertical: compact ? 1 : 3,
                  ),
                  child: Text(
                    'Ilustrasi',
                    style: AppText.caption.copyWith(
                      color: Colors.white,
                      fontSize: compact ? 9 : 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _fallback({required bool unavailable}) {
    final asset = place.illustrationAsset;
    if (asset.isEmpty) return _placeholder(unavailable: unavailable);
    return Image.asset(
      asset,
      height: height,
      width: width,
      fit: BoxFit.cover,
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
          _illustrated(child),
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(unavailable: unavailable),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (showcaseImage && place.illustrationAsset.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _fallback(unavailable: true),
      );
    }
    final ImageProvider? provider = place.imageAsset.isNotEmpty
        ? AssetImage(place.imageAsset)
        : place.photoImageUrl.isNotEmpty
        ? NetworkImage(place.photoImageUrl)
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: provider == null
          ? _fallback(unavailable: true)
          : Image(
              image: provider,
              height: height,
              width: width,
              fit: BoxFit.cover,
              excludeFromSemantics: place.imageIllustrative,
              semanticLabel: place.imageIllustrative
                  ? null
                  : 'Foto ${place.name}',
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                  frame != null || wasSynchronouslyLoaded
                  ? (place.imageIllustrative ? _illustrated(child) : child)
                  : _fallback(unavailable: false),
              errorBuilder: (context, error, stackTrace) =>
                  _fallback(unavailable: true),
            ),
    );
  }
}

/// Label kecil berikon untuk satu fasilitas.
class FacilityTag extends StatelessWidget {
  const FacilityTag({super.key, required this.facility, this.dense = false});

  final Facility facility;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(facility.icon, size: dense ? 14 : 16, color: AppColors.inkMuted),
        const SizedBox(width: AppSpace.xs),
        Flexible(
          child: Text(
            facility.label,
            style: dense
                ? AppText.caption
                : AppText.bodyMuted.copyWith(fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Baris ringkas dengan aksi buka detail dan simpan yang terpisah.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.showReason = false,
    this.mode,
    this.quickSave = false,
    this.compact = false,
    this.homeSummary = false,
    this.showcaseImage = false,
  });

  final Place place;
  final VoidCallback onTap;
  final bool showReason;
  final StudyMode? mode;
  final bool quickSave;
  final bool compact;
  final bool homeSummary;
  final bool showcaseImage;

  String get _reason =>
      (mode == null ? null : place.noteFor(mode!)) ?? place.reason;

  @override
  Widget build(BuildContext context) {
    final planner = quickSave ? PlannerScope.of(context) : null;
    final saved = planner?.isSaved(place.id) ?? false;
    final thumbnailSize = homeSummary
        ? 56.0
        : compact
        ? 46.0
        : MediaQuery.sizeOf(context).width < 360
        ? 52.0
        : 66.0;
    final saveLabel = saved ? 'Hapus dari simpanan' : 'Simpan tempat';
    final modes = mode == null ? place.studyModes : [mode!];
    final cafePrice = place.cafePriceLabel;
    return Material(
      color: homeSummary ? AppColors.background : AppColors.surface,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: homeSummary
                      ? const EdgeInsets.symmetric(vertical: 7)
                      : compact
                      ? const EdgeInsets.symmetric(vertical: AppSpace.md)
                      : const EdgeInsets.all(AppSpace.md),
                  child: Row(
                    crossAxisAlignment: homeSummary
                        ? CrossAxisAlignment.center
                        : CrossAxisAlignment.start,
                    children: [
                      PlaceImage(
                        place: place,
                        height: thumbnailSize,
                        width: thumbnailSize,
                        borderRadius: 12,
                        showcaseImage: showcaseImage,
                        showIllustrationBadge: !homeSummary || !showcaseImage,
                      ),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!compact)
                              Text(
                                place.name,
                                style: AppText.cardTitle.copyWith(fontSize: 15),
                              ),
                            if (place.area.isNotEmpty) ...[
                              if (!homeSummary)
                                const SizedBox(height: AppSpace.xs),
                              Text(
                                place.area +
                                    (homeSummary &&
                                            showcaseImage &&
                                            place.illustrationAsset.isNotEmpty
                                        ? ' · Ilustrasi'
                                        : ''),
                                style: AppText.caption,
                              ),
                            ],
                            if (compact)
                              Text(
                                place.name,
                                style: AppText.cardTitle.copyWith(
                                  fontSize: homeSummary ? 14 : 15,
                                  fontWeight: homeSummary
                                      ? FontWeight.w800
                                      : null,
                                ),
                              ),
                            if (!homeSummary)
                              const SizedBox(height: AppSpace.xs),
                            PlaceRatingLabel(
                              place: place,
                              homePreview: homeSummary,
                            ),
                            if (showReason && _reason.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                _reason,
                                maxLines: compact ? 2 : null,
                                overflow: compact
                                    ? TextOverflow.ellipsis
                                    : null,
                                style: AppText.bodyMuted.copyWith(
                                  fontSize: 13,
                                  height: 1.35,
                                ),
                              ),
                            ],
                            if (!compact &&
                                place.isPublished &&
                                modes.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                modes.map((value) => value.label).join(' · '),
                                style: AppText.caption.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (!homeSummary && cafePrice != null) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(
                                cafePrice,
                                style: AppText.label.copyWith(
                                  color: AppColors.primaryPressed,
                                  fontSize: 12,
                                ),
                              ),
                            ] else if (!compact &&
                                place.priceKnown &&
                                place.priceMax > 0) ...[
                              const SizedBox(height: AppSpace.xs),
                              Text(place.priceLabel, style: AppText.caption),
                            ],
                            if (!homeSummary &&
                                !showReason &&
                                place.facilities.isNotEmpty) ...[
                              const SizedBox(height: AppSpace.xs),
                              Wrap(
                                spacing: AppSpace.sm,
                                runSpacing: AppSpace.xs,
                                children: [
                                  for (final facility
                                      in place.facilityObjects.take(3))
                                    FacilityTag(
                                      facility: facility,
                                      dense: true,
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (planner != null)
            IconButton(
              tooltip: '$saveLabel: ${place.name}',
              color: AppColors.primary,
              style: homeSummary
                  ? IconButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      backgroundColor: saved
                          ? AppColors.primarySoft
                          : Colors.transparent,
                    )
                  : null,
              isSelected: saved,
              icon: const Icon(Icons.bookmark_border),
              selectedIcon: const Icon(Icons.bookmark),
              onPressed: planner.busy
                  ? null
                  : () => togglePlaceBookmark(context, planner, place.id),
            ),
        ],
      ),
    );
  }
}

const _featuredPadding = EdgeInsets.fromLTRB(11, 54, 11, 12);
final _featuredTitle = AppText.cardTitle.copyWith(
  fontSize: 16,
  fontWeight: FontWeight.w800,
  height: 1.16,
);
final _featuredArea = AppText.caption.copyWith(
  color: Colors.white,
  fontSize: 12,
  fontWeight: FontWeight.w700,
);
typedef _FeaturedHeights = ({double area, double title, double rating});

class FeaturedPlaceCards extends StatelessWidget {
  const FeaturedPlaceCards({
    super.key,
    required this.places,
    required this.onTap,
    this.showcaseIds = const {},
  }) : assert(places.length <= 2);

  final List<Place> places;
  final ValueChanged<Place> onTap;
  final Set<String> showcaseIds;

  // Setiap baris mengikuti teks terpanjang pada lebar kartu yang sebenarnya.
  _FeaturedHeights _measureRows(BuildContext context, double width) {
    final defaults = DefaultTextStyle.of(context);
    final bold = MediaQuery.boldTextOf(context);
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textWidthBasis: defaults.textWidthBasis,
      textHeightBehavior:
          defaults.textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    );

    double height(TextSpan span, TextStyle style) {
      final effectiveStyle = defaults.style.merge(style);
      painter
        ..text = TextSpan(
          style: bold
              ? effectiveStyle.copyWith(fontWeight: FontWeight.bold)
              : effectiveStyle,
          text: span.text,
          children: span.children,
        )
        ..layout(maxWidth: width - _featuredPadding.horizontal);
      return painter.height;
    }

    var areaHeight = 0.0;
    var titleHeight = 0.0;
    var ratingHeight = 0.0;
    for (final place in places) {
      areaHeight = math.max(
        areaHeight,
        height(TextSpan(text: place.area), AppText.caption),
      );
      titleHeight = math.max(
        titleHeight,
        height(TextSpan(text: place.name), _featuredTitle),
      );
      final rating = PlaceRatingLabel._content(
        context,
        place,
        onPhoto: true,
        homePreview: true,
      );
      ratingHeight = math.max(ratingHeight, height(rating.span, _featuredArea));
    }
    painter.dispose();
    return (area: areaHeight, title: titleHeight, rating: ratingHeight);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpace.sm;
        final oneColumn =
            constraints.maxWidth < 280 ||
            MediaQuery.textScalerOf(context).scale(14) > 19;
        final width = oneColumn
            ? constraints.maxWidth
            : (constraints.maxWidth - gap) / 2;
        if (oneColumn || places.length < 2) {
          return Wrap(
            runSpacing: gap,
            children: [
              for (final place in places)
                SizedBox(
                  width: width,
                  child: FeaturedPlaceCard(
                    place: place,
                    showcaseImage: showcaseIds.contains(place.id),
                    onTap: () => onTap(place),
                  ),
                ),
            ],
          );
        }

        final heights = _measureRows(context, width);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              for (final place in places)
                Expanded(
                  child: FeaturedPlaceCard._aligned(
                    heights,
                    place: place,
                    showcaseImage: showcaseIds.contains(place.id),
                    onTap: () => onTap(place),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class FeaturedPlaceCard extends StatelessWidget {
  const FeaturedPlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.showcaseImage = false,
  }) : _heights = (area: 0, title: 0, rating: 0);

  const FeaturedPlaceCard._aligned(
    this._heights, {
    required this.place,
    required this.onTap,
    required this.showcaseImage,
  });

  final Place place;
  final VoidCallback onTap;
  final bool showcaseImage;
  final _FeaturedHeights _heights;

  @override
  Widget build(BuildContext context) {
    final planner = PlannerScope.of(context);
    final saved = planner.isSaved(place.id);
    final bookmarkLabel = saved ? 'Hapus dari simpanan' : 'Simpan tempat';
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: PlaceImage(
              place: place,
              height: 198,
              borderRadius: 0,
              badgeAtTop: true,
              showcaseImage: showcaseImage,
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Color(0xA323140D),
                      Color(0xF51F120C),
                    ],
                    stops: [0.23, 0.59, 1],
                  ),
                ),
              ),
            ),
          ),
          InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 197),
              padding: _featuredPadding,
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: _heights.area),
                    child: Text(place.area, style: _featuredArea),
                  ),
                  const SizedBox(height: 2),
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: _heights.title),
                    child: Text(
                      place.name,
                      style: _featuredTitle.copyWith(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  ConstrainedBox(
                    constraints: BoxConstraints(minHeight: _heights.rating),
                    child: PlaceRatingLabel(
                      place: place,
                      onPhoto: true,
                      homePreview: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              tooltip: '$bookmarkLabel: ${place.name}',
              isSelected: saved,
              style: IconButton.styleFrom(
                backgroundColor: saved
                    ? AppColors.primarySoft
                    : AppColors.surface,
                foregroundColor: AppColors.ink,
                minimumSize: const Size(44, 44),
              ),
              icon: const Icon(Icons.bookmark_border, size: 18),
              selectedIcon: const Icon(
                Icons.bookmark,
                size: 18,
                color: AppColors.primary,
              ),
              onPressed: planner.busy
                  ? null
                  : () => togglePlaceBookmark(context, planner, place.id),
            ),
          ),
        ],
      ),
    );
  }
}

class PlaceRatingLabel extends StatelessWidget {
  const PlaceRatingLabel({
    super.key,
    required this.place,
    this.onPhoto = false,
    this.homePreview = false,
  });

  final Place place;
  final bool onPhoto;
  final bool homePreview;

  static const _showDemoRatings =
      kDebugMode && bool.fromEnvironment('SELA_DEMO_RATINGS');
  static final _style = AppText.caption.copyWith(color: AppColors.ink);

  static ({TextSpan span, String label}) _content(
    BuildContext context,
    Place place, {
    bool onPhoto = false,
    bool homePreview = false,
  }) {
    final publicRating = place.publicRating;
    if (publicRating == null) {
      if (homePreview && _showDemoRatings) {
        // Derive stable examples from the place ID instead of the list order.
        final seed = place.id.codeUnits.fold(
          0,
          (value, unit) => (value * 31 + unit) % 1000003,
        );
        final rating = ((38 + seed % 12) / 10)
            .toStringAsFixed(1)
            .replaceAll('.', ',');
        final reviews = MaterialLocalizations.of(context)
            .formatDecimal(7 + seed % 397);
        return (
          span: TextSpan(text: '★ $rating · $reviews ulasan (contoh)'),
          label: 'Contoh tampilan rating $rating dan $reviews ulasan',
        );
      }
      const unavailable = 'Rating belum tersedia';
      return (span: const TextSpan(text: unavailable), label: unavailable);
    }
    final count = publicRating.count;
    final provider = publicRating.provider;
    final value = publicRating.score.toStringAsFixed(1).replaceAll('.', ',');
    final reviews = count == null
        ? null
        : MaterialLocalizations.of(context).formatDecimal(count);
    return (
      span: TextSpan(
        children: [
          TextSpan(
            text: '★ ',
            style: TextStyle(color: onPhoto ? Colors.white : AppColors.primary),
          ),
          TextSpan(text: reviews == null ? value : '$value · $reviews ulasan'),
          if (provider != 'Google Maps') TextSpan(text: ' · $provider'),
        ],
      ),
      label: reviews == null
          ? 'Rating $provider $value'
          : 'Rating $provider $value, $reviews ulasan',
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = _content(
      context,
      place,
      onPhoto: onPhoto,
      homePreview: homePreview,
    );
    return Text.rich(
      content.span,
      style: onPhoto
          ? _featuredArea
          : place.publicRating == null
          ? AppText.caption
          : _style,
      semanticsLabel: content.label,
    );
  }
}

Future<void> togglePlaceBookmark(
  BuildContext context,
  StudyPlanner planner,
  String placeId,
) async {
  String message;
  try {
    await planner.toggleSaved(placeId);
    message = planner.isSaved(placeId)
        ? 'Tempat disimpan.'
        : 'Tempat dihapus dari simpanan.';
  } on PlatformException catch (error) {
    message = error.message ?? 'Simpanan tidak dapat diperbarui.';
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
