import 'package:flutter/material.dart';

import '../data/place_repository.dart';
import '../models/facility.dart';
import '../theme/app_theme.dart';

class AreaPicker extends StatelessWidget {
  const AreaPicker({
    super.key,
    required this.areas,
    required this.selected,
    required this.onSelected,
    this.allLabel = 'Semua kawasan',
    this.compact = false,
  });

  final List<String> areas;
  final String selected;
  final ValueChanged<String> onSelected;
  final String allLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Pilih kawasan',
      initialValue: selected,
      position: PopupMenuPosition.under,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      constraints: const BoxConstraints(minWidth: 148, maxWidth: 200),
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final area in ['', ...areas])
          PopupMenuItem(
            value: area,
            child: Semantics(
              selected: selected == area,
              child: Row(
                children: [
                  Icon(
                    selected == area ? Icons.circle : Icons.circle_outlined,
                    size: 9,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(child: Text(area.isEmpty ? 'Semua kawasan' : area)),
                ],
              ),
            ),
          ),
      ],
      child: Container(
        constraints: BoxConstraints(
          minHeight: 48,
          maxWidth: compact ? 120 : double.infinity,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? AppSpace.sm : AppSpace.md,
          vertical: AppSpace.sm,
        ),
        decoration: BoxDecoration(
          color: compact ? AppColors.headerControl : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: compact ? AppColors.primarySoft : AppColors.warmBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.place_outlined,
              size: compact ? 15 : 18,
              color: AppColors.primary,
            ),
            SizedBox(width: compact ? AppSpace.xs : AppSpace.sm),
            Flexible(
              child: Text(
                selected.isEmpty ? allLabel : selected,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label.copyWith(
                  color: AppColors.primary,
                  fontSize: compact ? 12 : null,
                ),
              ),
            ),
            SizedBox(width: compact ? AppSpace.xs : AppSpace.sm),
            Icon(
              Icons.expand_more,
              size: compact ? 15 : 18,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris chip untuk memilih suasana belajar.
class StudyModeChips extends StatelessWidget {
  const StudyModeChips({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<StudyMode> selected;
  final ValueChanged<StudyMode> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final mode in StudyMode.values)
          _Chip(
            label: mode.label,
            icon: mode.icon,
            selected: selected.contains(mode),
            onTap: () => onToggle(mode),
          ),
      ],
    );
  }
}

/// Baris chip fasilitas yang boleh dipakai sebagai filter.
class FacilityChips extends StatelessWidget {
  const FacilityChips({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final id in Facility.filterable)
          if (Facility.byId(id) case final facility?)
            _Chip(
              label: facility.label,
              icon: facility.icon,
              selected: selected.contains(id),
              onTap: () => onToggle(id),
            ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.ink;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.lg,
                vertical: 10,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final symbol?) ...[
                    Icon(symbol, size: 16, color: foreground),
                    const SizedBox(width: AppSpace.sm),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: AppText.label.copyWith(color: foreground),
                    ),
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

/// Kartu catatan bahwa seluruh data adalah contoh praktikum.
class DemoDataNote extends StatelessWidget {
  const DemoDataNote({super.key, required this.note, this.compact = false});

  final String note;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? AppSpace.md : AppSpace.lg),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              note,
              style: AppText.caption.copyWith(
                color: AppColors.primary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keadaan data yang gagal dimuat, dengan tombol coba lagi.
class DataErrorView extends StatelessWidget {
  const DataErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 32,
                color: AppColors.inkMuted,
              ),
              const SizedBox(height: AppSpace.lg),
              Text(
                'Katalog belum bisa dimuat',
                style: AppText.sectionTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                message,
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpace.xl),
              FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
            ],
          ),
        ),
      ),
    );
  }
}

class PlaceCategoryChips extends StatelessWidget {
  const PlaceCategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PlaceCategoryFilter selected;
  final ValueChanged<PlaceCategoryFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 4,
      children: [
        for (final filter in PlaceCategoryFilter.values)
          Semantics(
            selected: selected == filter,
            child: TextButton(
              onPressed: () => onSelected(filter),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(44, 44),
                foregroundColor: selected == filter
                    ? Colors.white
                    : AppColors.primary,
                backgroundColor: selected == filter
                    ? AppColors.primary
                    : AppColors.primarySoft,
                shape: const StadiumBorder(),
                textStyle: AppText.caption.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: Text(filter.label),
            ),
          ),
      ],
    );
  }
}
