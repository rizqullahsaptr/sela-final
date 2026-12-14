import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/study_planner.dart';
import '../models/place.dart';

Future<void> showStudyReminderPicker(
  BuildContext context,
  StudyPlanner planner,
  Place place,
) async {
  final now = DateTime.now();
  final existing = planner.reminders[place.id];
  final suggested = existing != null && existing.isAfter(now)
      ? existing
      : now.add(const Duration(minutes: 2));
  final date = await showDatePicker(
    context: context,
    initialDate: suggested,
    firstDate: now,
    lastDate: DateTime(now.year + 1, now.month, now.day),
    helpText: 'Pilih tanggal belajar',
    cancelText: 'Batal',
    confirmText: 'Lanjut',
  );
  if (date == null || !context.mounted) return;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(suggested),
    helpText: 'Pilih jam belajar',
    cancelText: 'Batal',
    confirmText: 'Atur pengingat',
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: child!,
    ),
  );
  if (time == null || !context.mounted) return;
  final planned = DateTime(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  var message = 'Pilih waktu yang belum lewat.';
  if (planned.isAfter(DateTime.now())) {
    try {
      await planner.setReminder(place, planned);
      message = 'Pengingat dijadwalkan.';
    } on PlatformException catch (error) {
      message = error.message ?? 'Pengingat gagal dijadwalkan.';
    }
  }
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
