import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../models/place.dart';
import 'place_photo_repository.dart';

class StudyPlanner extends ChangeNotifier {
  StudyPlanner({this.photoRepository = const PlacePhotoRepository(null)});

  final PlacePhotoRepository photoRepository;
  static const _channel = MethodChannel('sela/planner');

  Set<String> _saved = {};
  List<Map<String, dynamic>> _custom = [];
  List<Place> _personalPlaces = [];
  List<Map<String, dynamic>> _catalogCache = [];
  Map<String, DateTime> _reminders = {};
  bool _busy = false;

  bool get busy => _busy;
  bool get supportsReminders =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  Map<String, DateTime> get reminders => Map.unmodifiable(_reminders);

  bool isSaved(String id) => _saved.contains(id);

  Place? personalPlace(String id) {
    for (final place in _personalPlaces) {
      if (place.id == id) return place;
    }
    return null;
  }

  List<Place> catalog(List<Place> examples) => [
    ..._personalPlaces,
    ...examples,
  ];

  Iterable<Place> savedCatalog(List<Place> current) {
    return {
      for (final entry in _catalogCache) entry['id']: Place.fromJson(entry),
      for (final place in catalog(current)) place.id: place,
    }.values;
  }

  Future<void> rememberCatalog(List<Map<String, dynamic>> records) async {
    final merged = {
      for (final entry in _catalogCache)
        if (_saved.contains(entry['id']) || _reminders.containsKey(entry['id']))
          entry['id']: entry,
      for (final entry in records) entry['id']: entry,
    }.values.toList();
    _catalogCache = merged;
    if (!supportsReminders) return;
    try {
      await _channel.invokeMethod<void>('saveCatalog', jsonEncode(merged));
    } on PlatformException {
      // Catalog browsing still works if Android cannot persist the snapshot.
    }
  }

  Future<void> load() async {
    if (!supportsReminders) return;
    final state = await _channel.invokeMapMethod<String, String>('read');
    if (state == null) return;
    _saved = (jsonDecode(state['saved']!) as List).whereType<String>().toSet();
    _setCustom(
      (jsonDecode(state['places']!) as List)
          .whereType<Map<String, dynamic>>()
          .toList(),
    );
    _setReminders(state['reminders']!);
    _catalogCache = (jsonDecode(state['catalog'] ?? '[]') as List)
        .whereType<Map<String, dynamic>>()
        .toList();
  }

  void _setCustom(List<Map<String, dynamic>> items) {
    _custom = items;
    _personalPlaces = items.map(Place.fromJson).toList(growable: false);
  }

  void _setReminders(String raw) {
    final values = jsonDecode(raw) as Map<String, dynamic>;
    _reminders = values.map(
      (id, epoch) =>
          MapEntry(id, DateTime.fromMillisecondsSinceEpoch(epoch as int)),
    );
  }

  Future<void> refreshReminders() async {
    if (!supportsReminders || busy) return;
    try {
      final raw = await _channel.invokeMethod<String>('reminders');
      if (raw == null || busy) return;
      final previous = _reminders;
      _setReminders(raw);
      if (!mapEquals(previous, _reminders)) notifyListeners();
    } on PlatformException {
      // Keep the last known schedule when the platform cannot refresh it.
    }
  }

  Future<void> toggleSaved(String id) => _change(() async {
    final saved = {..._saved};
    if (!saved.remove(id)) saved.add(id);
    if (supportsReminders) {
      await _channel.invokeMethod<void>(
        'saveBookmarks',
        jsonEncode(saved.toList()),
      );
    }
    _saved = saved;
  });

  Future<void> savePlace(Map<String, dynamic> data) => _change(() async {
    final next = [data, ..._custom.where((item) => item['id'] != data['id'])];
    if (supportsReminders) {
      await _channel.invokeMethod<void>('savePlaces', jsonEncode(next));
    }
    _setCustom(next);
  });

  Future<void> setReminder(Place place, DateTime time) => _change(() async {
    await _channel.invokeMethod<void>('schedule', {
      'id': place.id,
      'name': place.name,
      'epoch': time.millisecondsSinceEpoch,
    });
    _reminders[place.id] = time;
  });

  Future<void> cancelReminder(String id) => _change(() async {
    await _channel.invokeMethod<void>('cancel', id);
    _reminders.remove(id);
  });

  Future<void> _change(AsyncCallback update) async {
    if (_busy) return;
    _busy = true;
    notifyListeners();
    try {
      await update();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}

class PlannerScope extends InheritedNotifier<StudyPlanner> {
  const PlannerScope({
    super.key,
    required StudyPlanner planner,
    required super.child,
  }) : super(notifier: planner);

  static StudyPlanner of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlannerScope>()!.notifier!;
}
