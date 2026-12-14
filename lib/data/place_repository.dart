import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;

import '../models/facility.dart';
import '../models/place.dart';

/// Hasil pemuatan data: daftar tempat beserta catatan sumber data.
class PlaceData {
  const PlaceData({
    required this.places,
    required this.note,
    this.records = const [],
  });

  final List<Place> places;
  final String note;
  final List<Map<String, dynamic>> records;
}

/// Kesalahan yang bisa ditampilkan ke pengguna saat aset data gagal dibaca.
class PlaceDataException implements Exception {
  const PlaceDataException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lapisan tunggal antara data dan UI.
///
/// Katalog publik dimuat lewat HTTP. Aset lama dapat dibaca untuk simpanan UTS.
class PlaceRepository {
  const PlaceRepository({
    this.assetPath = 'assets/data/places.json',
    this.bundle,
    this.apiBaseUrl,
    this.client,
  });

  final String assetPath;
  final AssetBundle? bundle;
  final String? apiBaseUrl;
  final http.Client? client;

  AssetBundle get _assetBundle => bundle ?? rootBundle;

  Future<PlaceData> load() async {
    final baseUrl = apiBaseUrl;
    if (baseUrl == null) return loadExamples();
    final base = Uri.tryParse(baseUrl);
    if (base == null ||
        !base.hasAuthority ||
        (base.scheme != 'https' && base.scheme != 'http')) {
      throw const PlaceDataException('Alamat REST API belum dikonfigurasi.');
    }

    final transport = client ?? http.Client();
    try {
      final segments = base.pathSegments.where((segment) => segment.isNotEmpty);
      final response = await transport
          .get(
            base.replace(pathSegments: [...segments, 'places']),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) {
        throw PlaceDataException(
          'Server katalog mengembalikan HTTP ${response.statusCode}.',
        );
      }
      return _decode(utf8.decode(response.bodyBytes), remote: true);
    } on TimeoutException {
      throw const PlaceDataException('Waktu pemuatan katalog habis.');
    } on http.ClientException {
      throw const PlaceDataException('Koneksi ke REST API belum tersedia.');
    } on FormatException {
      throw const PlaceDataException('Respons katalog tidak dapat dibaca.');
    } finally {
      if (client == null) transport.close();
    }
  }

  Future<PlaceData> loadExamples() async {
    final String raw;
    try {
      raw = await _assetBundle.loadString(assetPath);
    } catch (_) {
      throw const PlaceDataException(
        'Data tempat tidak dapat dibaca. Pastikan berkas assets/data/places.json '
        'terdaftar pada pubspec.yaml.',
      );
    }
    return _decode(raw, remote: false);
  }

  PlaceData _decode(String raw, {required bool remote}) {
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      throw const PlaceDataException('Format data tempat tidak valid.');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const PlaceDataException('Struktur data tempat tidak sesuai.');
    }

    final rawPlaces = decoded['places'];
    if (rawPlaces is! List) {
      throw const PlaceDataException(
        'Daftar tempat tidak ditemukan pada data.',
      );
    }

    final records = <Map<String, dynamic>>[];
    final ids = <String>{};
    for (final item in rawPlaces) {
      if (item is! Map<String, dynamic>) {
        if (remote) {
          throw const PlaceDataException('Entri katalog tidak valid.');
        }
        continue;
      }
      if (remote) {
        final id = item['id'];
        final name = item['name'];
        final area = item['area'];
        final source = Uri.tryParse(item['sourceUrl']?.toString() ?? '');
        if (id is! String ||
            !id.startsWith('malang-') ||
            id == 'malang-' ||
            !ids.add(id) ||
            name is! String ||
            name.trim().isEmpty ||
            area is! String ||
            area.trim().isEmpty ||
            source == null ||
            source.scheme != 'https' ||
            !source.hasAuthority) {
          throw const PlaceDataException(
            'Identitas atau sumber tempat tidak valid.',
          );
        }
      }
      records.add(item);
    }

    if (records.isEmpty && !remote) {
      throw const PlaceDataException('Data tempat masih kosong.');
    }

    final note = decoded['dataNote'];
    return PlaceData(
      places: List.unmodifiable(records.map(Place.fromJson)),
      records: List.unmodifiable(records),
      note: remote
          ? ''
          : note is String && note.trim().isNotEmpty
          ? note.trim()
          : 'Data tempat dan harga merupakan contoh untuk praktikum.',
    );
  }
}

/// Kriteria penyaringan dan pengurutan yang dipakai halaman daftar.
///
/// Objek ini bersifat immutable supaya keadaan filter mudah dibandingkan,
/// disalin, dan diuji tanpa efek samping.
class PlaceQuery {
  const PlaceQuery({
    this.keyword = '',
    this.area = '',
    this.modes = const <StudyMode>{},
    this.facilities = const <String>{},
    this.cafesOnly = false,
    this.sort = PlaceSort.recommended,
  });

  final String keyword;
  final String area;
  final Set<StudyMode> modes;
  final Set<String> facilities;
  final bool cafesOnly;
  final PlaceSort sort;

  bool get hasFilters => keyword.trim().isNotEmpty || activeFilterCount != 0;

  int get activeFilterCount =>
      modes.length +
      facilities.length +
      (area.isEmpty ? 0 : 1) +
      (cafesOnly ? 1 : 0);

  PlaceCategoryFilter get category => cafesOnly
      ? PlaceCategoryFilter.cafe
      : switch (modes.singleOrNull) {
          StudyMode.focus => PlaceCategoryFilter.focus,
          StudyMode.group => PlaceCategoryFilter.group,
          null => PlaceCategoryFilter.all,
        };

  PlaceQuery withCategory(PlaceCategoryFilter category) => copyWith(
    cafesOnly: category == PlaceCategoryFilter.cafe,
    modes: switch (category) {
      PlaceCategoryFilter.focus => const {StudyMode.focus},
      PlaceCategoryFilter.group => const {StudyMode.group},
      _ => const {},
    },
  );

  PlaceQuery copyWith({
    String? keyword,
    String? area,
    Set<StudyMode>? modes,
    Set<String>? facilities,
    bool? cafesOnly,
    PlaceSort? sort,
  }) {
    return PlaceQuery(
      keyword: keyword ?? this.keyword,
      area: area ?? this.area,
      modes: modes ?? this.modes,
      facilities: facilities ?? this.facilities,
      cafesOnly: cafesOnly ?? this.cafesOnly,
      sort: sort ?? this.sort,
    );
  }

  PlaceQuery cleared() => PlaceQuery(sort: sort);

  PlaceQuery toggledMode(StudyMode mode) {
    final next = Set<StudyMode>.of(modes);
    if (!next.remove(mode)) next.add(mode);
    return copyWith(modes: next);
  }

  PlaceQuery toggledFacility(String id) {
    final next = Set<String>.of(facilities);
    if (!next.remove(id)) next.add(id);
    return copyWith(facilities: next);
  }

  /// Terapkan pencarian, filter, lalu pengurutan.
  ///
  /// Filter antar-kategori digabung dengan logika DAN: tempat harus memenuhi
  /// semua suasana terpilih dan memiliki semua fasilitas terpilih. Ini membuat
  /// hasil makin sempit ketika pengguna menambah kriteria.
  List<Place> apply(List<Place> source) {
    final filtered = source.where((place) {
      if (!place.matchesQuery(keyword)) return false;
      if (area.isNotEmpty && place.area != area) return false;
      if (cafesOnly && !place.isCafe) return false;
      if (modes.isNotEmpty && !modes.every(place.supports)) return false;
      if (facilities.isNotEmpty &&
          !facilities.every(place.facilities.contains)) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      switch (sort) {
        case PlaceSort.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case PlaceSort.priceAsc:
          final byPrice = a.priceForSorting.compareTo(b.priceForSorting);
          return byPrice != 0
              ? byPrice
              : a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case PlaceSort.recommended:
          // Tempat yang cocok dengan lebih banyak suasana dan lebih murah tampil lebih dulu.
          final byMode = b.studyModes.length.compareTo(a.studyModes.length);
          if (byMode != 0) return byMode;
          return a.priceForSorting.compareTo(b.priceForSorting);
      }
    });
    return filtered;
  }
}

enum PlaceCategoryFilter {
  all('Semua'),
  cafe('Kafe'),
  focus('Nugas mandiri'),
  group('Diskusi kelompok');

  const PlaceCategoryFilter(this.label);
  final String label;
}

enum PlaceSort {
  recommended('Rekomendasi'),
  nameAsc('Nama A–Z'),
  priceAsc('Biaya terendah');

  const PlaceSort(this.label);

  final String label;
}

List<String> catalogAreas(Iterable<Place> places) =>
    places
        .map((place) => place.area)
        .where((area) => area.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
