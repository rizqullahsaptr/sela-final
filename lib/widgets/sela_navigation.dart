import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'filter_chips.dart';

enum SelaTab {
  home('Beranda', Icons.home_outlined),
  saved('Tersimpan', Icons.bookmark_border),
  explore('Jelajah', Icons.explore_outlined),
  reminders('Pengingat', Icons.event_available_outlined),
  map('Peta', Icons.map_outlined);

  const SelaTab(this.label, this.icon);

  final String label;
  final IconData icon;
}

class SelaHeader extends StatelessWidget {
  const SelaHeader({
    super.key,
    required this.areas,
    required this.selectedArea,
    required this.onAreaSelected,
    required this.onReminders,
    required this.onProfile,
    this.profileInitial,
  });

  final List<String> areas;
  final String selectedArea;
  final ValueChanged<String> onAreaSelected;
  final VoidCallback onReminders;
  final VoidCallback onProfile;
  final String? profileInitial;

  @override
  Widget build(BuildContext context) {
    final area = Align(
      alignment: Alignment.centerLeft,
      child: areas.isEmpty
          ? const Text('Malang', style: AppText.label)
          : AreaPicker(
              areas: areas,
              selected: selectedArea,
              allLabel: 'Malang',
              compact: true,
              onSelected: onAreaSelected,
            ),
    );
    const logo = Text('Sela', style: AppText.wordmark);
    final actions = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Buka pengingat',
          onPressed: onReminders,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.warmBorder),
          ),
          icon: const Icon(Icons.notifications_none, size: 21),
        ),
        const SizedBox(width: AppSpace.xs),
        IconButton(
          tooltip: 'Buka profil',
          onPressed: onProfile,
          style: IconButton.styleFrom(backgroundColor: AppColors.primarySoft),
          icon: profileInitial == null
              ? const Icon(Icons.person_outline, size: 19)
              : Text(profileInitial!, style: AppText.label),
        ),
      ],
    );
    return Container(
      color: AppColors.header,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 7, 16, 5),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    constraints.maxWidth < 286 ||
                    MediaQuery.textScalerOf(context).scale(14) > 19;
                if (stacked) {
                  return Column(
                    children: [
                      logo,
                      const SizedBox(height: AppSpace.xs),
                      Row(
                        children: [
                          Expanded(child: area),
                          actions,
                        ],
                      ),
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: area),
                    const SizedBox(width: AppSpace.sm),
                    logo,
                    const SizedBox(width: AppSpace.sm),
                    Expanded(child: actions),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class SelaDock extends StatelessWidget {
  const SelaDock({super.key, required this.tab, required this.onSelected});

  final SelaTab tab;
  final ValueChanged<SelaTab> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 490),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.dock,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x303A2922),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.xs),
              child: Row(
                children: [
                  for (final destination in SelaTab.values)
                    Expanded(
                      child: _DockItem(
                        destination: destination,
                        selected: tab == destination,
                        onTap: () => onSelected(destination),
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

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SelaTab destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final explore = destination == SelaTab.explore;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.dockActive : Colors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 29,
                  height: 29,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: explore ? AppColors.primarySoft : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    destination.icon,
                    size: 19,
                    color: explore ? AppColors.primary : Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    destination.label,
                    style: AppText.label.copyWith(
                      fontSize: 10.5,
                      height: 1.18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
