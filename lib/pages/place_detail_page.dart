import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import '../data/account_session.dart';
import '../data/study_planner.dart';
import '../models/facility.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/filter_chips.dart';
import '../widgets/google_place_photo.dart';
import '../widgets/place_card.dart';
import '../widgets/place_links.dart';
import '../widgets/study_reminder_picker.dart';
import 'account_page.dart';
import 'place_editor_page.dart';
import 'profile_page.dart';

/// Halaman detail satu tempat: foto, informasi lengkap, dan kecocokan aktivitas.
class PlaceDetailPage extends StatelessWidget {
  const PlaceDetailPage({
    super.key,
    required this.place,
    required this.dataNote,
  });

  final Place place;
  final String dataNote;

  Future<void> _visit(
    BuildContext context,
    AccountSession session,
    Place place,
  ) async {
    if (session.visitFor(place.id) != null) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => ProfilePage(places: [place])),
      );
      return;
    }
    if (session.account == null) {
      final signedIn = await Navigator.of(context)
          .push<bool>(MaterialPageRoute(builder: (_) => const AccountPage()));
      if (signedIn != true || !context.mounted) return;
    }
    final saved = await session.recordVisit(place.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved
              ? 'Kunjungan tercatat di Profil.'
              : session.error ?? 'Kunjungan belum bisa dicatat.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final planner = PlannerScope.of(context);
    final session = AccountScope.maybeOf(context);
    final personalPlace = planner.personalPlace(place.id);
    final displayedPlace = personalPlace ?? place;
    final saved = planner.isSaved(place.id);
    final saveLabel = saved ? 'Hapus dari simpanan' : 'Simpan tempat';
    final hasReminder = planner.reminders.containsKey(place.id);
    final canVisit = session != null && displayedPlace.isPublished;
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final gutter = wide ? AppSpace.xxl : 15.0;
    return Scaffold(
      bottomNavigationBar: planner.supportsReminders || canVisit
          ? SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 728),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpace.xs,
                    children: [
                      if (planner.supportsReminders)
                        FilledButton.icon(
                          icon: const Icon(Icons.notifications_none, size: 19),
                          label: Text(
                            hasReminder ? 'Ubah pengingat' : 'Atur pengingat',
                          ),
                          onPressed: planner.busy
                              ? null
                              : () => showStudyReminderPicker(
                                  context,
                                  planner,
                                  displayedPlace,
                                ),
                        ),
                      if (canVisit)
                        OutlinedButton.icon(
                          onPressed: session.busy
                              ? null
                              : () => _visit(context, session, displayedPlace),
                          icon: const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                          ),
                          label: Text(
                            session.visitFor(place.id) == null
                                ? 'Sudah berkunjung'
                                : 'Lihat riwayat kunjungan',
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            )
          : null,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.header,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
            title: const Text('Detail tempat', style: AppText.sectionTitle),
            actions: [
              IconButton(
                tooltip: saveLabel,
                icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
                onPressed: planner.busy
                    ? null
                    : () => togglePlaceBookmark(context, planner, place.id),
              ),
              if (personalPlace != null)
                IconButton(
                  tooltip: 'Edit tempat pribadi',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlaceEditorPage(place: personalPlace),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (displayedPlace.hasPhoto ||
                        displayedPlace.isPublished ||
                        displayedPlace.googlePlaceId.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(gutter, 14, gutter, 0),
                        child: Builder(
                          builder: (_) {
                            final height = wide ? 260.0 : 180.0;
                            final fallback = PlaceImage(
                              place: displayedPlace,
                              height: height,
                              width: double.infinity,
                            );
                            final id = displayedPlace.googlePlaceId;
                            return id.isEmpty
                                ? fallback
                                : SavedGooglePlacePhoto(
                                    id: id,
                                    repository: planner.photoRepository,
                                    height: height,
                                    fallback: fallback,
                                  );
                          },
                        ),
                      ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        12,
                        gutter,
                        AppSpace.xxxl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayedPlace.area,
                            style: AppText.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          Text(
                            displayedPlace.name,
                            style: AppText.title.copyWith(
                              fontSize: 30,
                              height: 1.05,
                            ),
                          ),
                          if (displayedPlace.address.isNotEmpty) ...[
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              displayedPlace.address,
                              style: AppText.bodyMuted.copyWith(fontSize: 12),
                            ),
                          ],
                          const SizedBox(height: 10),
                          if (displayedPlace.isPublished &&
                              displayedPlace.description.isNotEmpty) ...[
                            Text(
                              displayedPlace.description,
                              style: AppText.bodyText,
                            ),
                            const SizedBox(height: AppSpace.md),
                          ],
                          _PlaceFacts(place: displayedPlace),
                          const SizedBox(height: 13),
                          if (displayedPlace.photoPageUrl.isNotEmpty)
                            TextButton.icon(
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Lihat foto lokasi'),
                              onPressed: () => openPlaceLink(
                                context,
                                displayedPlace.photoPageUrl,
                              ),
                            ),
                          if (displayedPlace.studyModes.isNotEmpty) ...[
                            const Text(
                              'Cocok untuk',
                              style: AppText.sectionTitle,
                            ),
                            const SizedBox(height: AppSpace.xs),
                            _SuitabilityList(place: displayedPlace),
                            const SizedBox(height: AppSpace.md),
                          ],
                          if (displayedPlace.visitNote.isNotEmpty) ...[
                            const Text(
                              'Sebelum datang',
                              style: AppText.sectionTitle,
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              displayedPlace.visitNote,
                              style: AppText.bodyMuted,
                            ),
                            const SizedBox(height: AppSpace.md),
                          ],
                          if (displayedPlace.isPublished)
                            _PlaceSource(place: displayedPlace),
                          if (!displayedPlace.imageIllustrative &&
                              displayedPlace.imageCredit.isNotEmpty)
                            Text(
                              displayedPlace.imageCredit,
                              style: AppText.caption,
                            ),
                          if (displayedPlace.photoLicenseUrl.isNotEmpty)
                            TextButton(
                              onPressed: () => openPlaceLink(
                                context,
                                displayedPlace.photoLicenseUrl,
                              ),
                              child: const Text('Lisensi foto'),
                            ),
                          if (displayedPlace.atmosphere.isNotEmpty) ...[
                            _AtmosphereCard(
                              atmosphere: displayedPlace.atmosphere,
                            ),
                            const SizedBox(height: AppSpace.xl),
                          ],
                          if (!displayedPlace.isPublished &&
                              displayedPlace.description.isNotEmpty) ...[
                            const Text(
                              'Tentang tempat ini',
                              style: AppText.sectionTitle,
                            ),
                            const SizedBox(height: AppSpace.md),
                            Text(
                              displayedPlace.description,
                              style: AppText.bodyText,
                            ),
                            const SizedBox(height: AppSpace.xl),
                          ],
                          if (displayedPlace.facilityObjects.isNotEmpty) ...[
                            const SizedBox(height: AppSpace.xl),
                            const Text(
                              'Fasilitas',
                              style: AppText.sectionTitle,
                            ),
                            const SizedBox(height: AppSpace.md),
                            _FacilityGrid(
                              facilities: displayedPlace.facilityObjects,
                            ),
                          ],
                          const SizedBox(height: AppSpace.xl),
                          if (!displayedPlace.isPublished &&
                              personalPlace == null &&
                              dataNote.isNotEmpty)
                            DemoDataNote(note: dataNote, compact: true)
                          else if (personalPlace != null)
                            const Text(
                              'Tempat pribadi',
                              style: AppText.bodyMuted,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceFacts extends StatelessWidget {
  const _PlaceFacts({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final labels = MaterialLocalizations.of(context);
    final mapsUri = Uri.tryParse(place.mapsUrl);
    final hasMaps =
        mapsUri != null &&
        mapsUri.scheme == 'https' &&
        mapsUri.host == 'www.google.com' &&
        (mapsUri.path == '/maps' || mapsUri.path.startsWith('/maps/'));
    final publicRating = place.publicRating;
    final rating = publicRating?.score;
    final reviews = publicRating?.count;
    final checked = publicRating?.checkedAt;
    final provider = publicRating?.provider;
    final sourceUrl = publicRating?.sourceUrl ?? '';
    final showRating =
        rating != null &&
        reviews != null &&
        checked != null &&
        (provider != 'Google Maps' || hasMaps);
    final facts = <(String, String, String?)>[
      if (place.priceKnown && place.priceMax > 0)
        (
          'Kisaran biaya',
          place.cafePriceLabel ?? place.priceLabel,
          place.priceNote.isEmpty ? null : place.priceNote,
        ),
      if (showRating)
        (
          'Rating $provider ★',
          '${rating.toStringAsFixed(1).replaceAll('.', ',')} / 5'
              ' · ${labels.formatDecimal(reviews)} ulasan',
          'Dicek ${labels.formatShortDate(checked)}',
        ),
      if (place.openingHours.isNotEmpty) ('Jam buka', place.openingHours, null),
    ];

    if (facts.isEmpty && !hasMaps) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.warmSurface,
        border: Border.all(color: AppColors.warmDivider),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 9, 10, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (facts.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final twoColumns =
                      facts.length >= 2 &&
                      constraints.maxWidth >= 242 &&
                      MediaQuery.textScalerOf(context).scale(14) <= 18;
                  final width = twoColumns
                      ? (constraints.maxWidth - AppSpace.md) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: AppSpace.md,
                    runSpacing: AppSpace.md,
                    children: [
                      for (final (label, value, caption) in facts)
                        SizedBox(
                          width: width,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: AppText.caption),
                              const SizedBox(height: 2),
                              Text(value, style: AppText.label),
                              if (caption != null)
                                Text(caption, style: AppText.caption),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            if (hasMaps)
              TextButton.icon(
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                icon: const Icon(Icons.open_in_new),
                label: Text(
                  showRating && provider == 'Google Maps'
                      ? 'Lihat ulasan di Google Maps'
                      : 'Lihat di Google Maps',
                ),
                onPressed: () => openPlaceLink(context, mapsUri.toString()),
              ),
            if (showRating && sourceUrl.isNotEmpty)
              TextButton(
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                onPressed: () => openPlaceLink(context, sourceUrl),
                child: const Text('Sumber angka rating'),
              ),
          ],
        ),
      ),
    );
  }
}

class _PlaceSource extends StatelessWidget {
  const _PlaceSource({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final checked = DateTime.tryParse(place.verifiedAt);
    final date = checked == null
        ? null
        : MaterialLocalizations.of(context).formatShortDate(checked);
    final missing = [
      if (!place.priceKnown) 'biaya',
      if (place.openingHours.isEmpty) 'jam buka',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (missing.isNotEmpty)
          Text(
            'Konfirmasi ${missing.join(' dan ')} ke pengelola.',
            style: AppText.caption,
          )
        else if (date != null)
          Text('Info tempat dicek $date', style: AppText.caption),
        TextButton.icon(
          icon: const Icon(Icons.open_in_new),
          label: Text(
            place.sourceLabel.isEmpty
                ? 'Cek info pengelola'
                : place.sourceLabel,
          ),
          onPressed: () => openPlaceLink(context, place.sourceUrl),
        ),
        if (place.priceSourceUrl.isNotEmpty)
          TextButton.icon(
            icon: const Icon(Icons.open_in_new),
            label: const Text('Lihat menu dan harga'),
            onPressed: () => openPlaceLink(context, place.priceSourceUrl),
          ),
      ],
    );
  }
}

class _AtmosphereCard extends StatelessWidget {
  const _AtmosphereCard({required this.atmosphere});

  final String atmosphere;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suasana',
            style: AppText.caption.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            atmosphere,
            style: AppText.label.copyWith(
              color: AppColors.primary,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}

/// Menjelaskan untuk aktivitas apa tempat ini cocok, diambil dari data tempat.
class _SuitabilityList extends StatelessWidget {
  const _SuitabilityList({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final mode in place.studyModes)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(mode.icon, size: 18, color: AppColors.primary),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mode.label, style: AppText.label),
                      const SizedBox(height: 2),
                      if (place.noteFor(mode) case final note?)
                        Text(note, style: AppText.bodyMuted),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _FacilityGrid extends StatelessWidget {
  const _FacilityGrid({required this.facilities});

  final List<Facility> facilities;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 2 : 1;
        final gap = AppSpace.sm;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final facility in facilities)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.md,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Icon(facility.icon, size: 18, color: AppColors.primary),
                      const SizedBox(width: AppSpace.md),
                      Expanded(
                        child: Text(
                          facility.label,
                          style: AppText.bodyMuted.copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
