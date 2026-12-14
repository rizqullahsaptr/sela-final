import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/study_planner.dart';
import '../models/place.dart';
import '../theme/app_theme.dart';
import '../widgets/place_card.dart';
import '../widgets/study_reminder_picker.dart';
import 'place_detail_page.dart';

class SavedPlacesPage extends StatefulWidget {
  const SavedPlacesPage({
    super.key,
    required this.examples,
    required this.dataNote,
    this.onBrowse,
    this.remindersOnly = false,
  });

  final List<Place> examples;
  final String dataNote;
  final VoidCallback? onBrowse;
  final bool remindersOnly;

  @override
  State<SavedPlacesPage> createState() => _SavedPlacesPageState();
}

class _SavedPlacesPageState extends State<SavedPlacesPage> {
  Timer? _refreshTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final planner = PlannerScope.of(context);
    if (planner.supportsReminders && _refreshTimer == null) {
      planner.refreshReminders();
      _refreshTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => planner.refreshReminders(),
      );
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _cancel(StudyPlanner planner, String id) async {
    try {
      await planner.cancelReminder(id);
      if (mounted) _show('Pengingat dibatalkan.');
    } on PlatformException catch (error) {
      if (mounted) _show(error.message ?? 'Pengingat gagal dibatalkan.');
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _open(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PlaceDetailPage(place: place, dataNote: widget.dataNote),
      ),
    );
  }

  String _format(DateTime time) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.day} ${months[time.month - 1]} ${time.year} · $hour.$minute';
  }

  @override
  Widget build(BuildContext context) {
    final planner = PlannerScope.of(context);
    final catalog = {
      for (final place in planner.savedCatalog(widget.examples))
        place.id: place,
    };
    final reminders =
        planner.reminders.entries
            .where((entry) => catalog.containsKey(entry.key))
            .toList()
          ..sort((first, second) => first.value.compareTo(second.value));
    final bookmarks = catalog.values.where(
      (place) => planner.isSaved(place.id),
    );
    final showSchedule = widget.remindersOnly || widget.onBrowse == null;
    final visibleBookmarks = widget.remindersOnly
        ? const <Place>[]
        : bookmarks.toList(growable: false);
    final padding = MediaQuery.sizeOf(context).width >= 720
        ? AppSpace.xxl
        : AppSpace.lg;

    return Scaffold(
      appBar: widget.onBrowse == null ? AppBar() : null,
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                padding,
                AppSpace.lg,
                padding,
                AppSpace.xxl,
              ),
              children: [
                if (widget.remindersOnly)
                  _SavedHeading(count: reminders.length, reminders: true)
                else ...[
                  _SavedHeading(count: visibleBookmarks.length),
                  const SizedBox(height: AppSpace.md),
                  const Divider(
                    height: 2,
                    thickness: 2,
                    color: AppColors.headerRule,
                  ),
                ],
                if (widget.remindersOnly && reminders.isEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  const Text(
                    'Belum ada pengingat belajar.',
                    style: AppText.bodyMuted,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  if (widget.onBrowse case final browse?)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilledButton(
                        onPressed: browse,
                        child: const Text('Cari tempat belajar'),
                      ),
                    ),
                ],
                if (showSchedule && reminders.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xl),
                  if (!widget.remindersOnly)
                    const Text(
                      'Pengingat belajar',
                      style: AppText.sectionTitle,
                    ),
                  for (final entry in reminders)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.sm),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpace.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpace.sm,
                            children: [
                              InkWell(
                                onTap: () => _open(catalog[entry.key]!),
                                borderRadius: BorderRadius.circular(12),
                                child: Row(
                                  children: [
                                    PlaceImage(
                                      place: catalog[entry.key]!,
                                      width: 54,
                                      height: 54,
                                      borderRadius: 12,
                                    ),
                                    const SizedBox(width: AppSpace.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _format(entry.value),
                                            style: AppText.caption,
                                          ),
                                          Text(
                                            catalog[entry.key]!.name,
                                            style: AppText.cardTitle,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Wrap(
                                spacing: AppSpace.sm,
                                children: [
                                  OutlinedButton(
                                    onPressed: planner.busy
                                        ? null
                                        : () => showStudyReminderPicker(
                                            context,
                                            planner,
                                            catalog[entry.key]!,
                                          ),
                                    child: const Text('Ubah jadwal'),
                                  ),
                                  OutlinedButton(
                                    onPressed: planner.busy
                                        ? null
                                        : () => _cancel(planner, entry.key),
                                    child: const Text('Batalkan'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const Divider(height: AppSpace.xl),
                ],
                const SizedBox(height: AppSpace.lg),
                if (visibleBookmarks.isEmpty && !widget.remindersOnly)
                  _EmptyBookmarks(
                    onBrowse:
                        widget.onBrowse ?? () => Navigator.of(context).pop(),
                  )
                else if (visibleBookmarks.isNotEmpty) ...[
                  if (widget.remindersOnly ||
                      (showSchedule && reminders.isNotEmpty))
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpace.md),
                      child: Text(
                        'Daftar simpanan',
                        style: AppText.sectionTitle,
                      ),
                    ),
                  for (final place in visibleBookmarks)
                    PlaceCard(
                      place: place,
                      onTap: () => _open(place),
                      compact: true,
                      quickSave: true,
                    ),
                  if (!planner.supportsReminders)
                    const Text(
                      'Pengingat tersedia di aplikasi Android.',
                      style: AppText.bodyMuted,
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedHeading extends StatelessWidget {
  const _SavedHeading({required this.count, this.reminders = false});

  final bool reminders;

  final int count;

  @override
  Widget build(BuildContext context) {
    final diameter = MediaQuery.textScalerOf(context)
        .scale(44)
        .clamp(44.0, 64.0);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              reminders ? 'Pengingat' : 'Tersimpan',
              style: AppText.title.copyWith(
                fontSize: 38,
                height: 1.04,
                letterSpacing: -0.7,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpace.md),
        Semantics(
          container: true,
          label: reminders ? '$count pengingat' : '$count tempat tersimpan',
          excludeSemantics: true,
          child: Container(
            width: diameter,
            height: diameter,
            padding: const EdgeInsets.all(AppSpace.sm),
            decoration: const ShapeDecoration(
              color: AppColors.primarySoft,
              shape: CircleBorder(
                side: BorderSide(color: AppColors.warmBorder),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.bookmark,
                    color: AppColors.primary,
                    size: 17,
                  ),
                  Text(
                    MaterialLocalizations.of(context).formatDecimal(count),
                    style: AppText.label.copyWith(
                      color: AppColors.primaryPressed,
                      fontSize: 16,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyBookmarks extends StatelessWidget {
  const _EmptyBookmarks({required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl),
      decoration: BoxDecoration(
        color: AppColors.warmSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.warmDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.bookmark_border, color: AppColors.primary, size: 28),
          const SizedBox(height: AppSpace.md),
          const Text('Belum ada tempat tersimpan', style: AppText.sectionTitle),
          const SizedBox(height: AppSpace.sm),
          const Text(
            'Buka detail tempat dan pilih Simpan untuk menemukannya lagi di sini.',
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: AppSpace.lg),
          FilledButton(
            onPressed: onBrowse,
            child: const Text('Jelajahi tempat'),
          ),
        ],
      ),
    );
  }
}
