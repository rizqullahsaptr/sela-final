import 'facility.dart';

typedef PublicPlaceRating = ({
  double score,
  int? count,
  String provider,
  DateTime? checkedAt,
  String sourceUrl,
});

/// Model satu tempat belajar.
///
/// Bentuk field mengikuti `assets/data/places.json` sehingga penggantian sumber
/// data lokal menjadi API hanya perlu menyesuaikan lapisan repository.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.area,
    required this.address,
    required this.description,
    required this.atmosphere,
    required this.studyModes,
    required this.modeNotes,
    required this.facilities,
    required this.priceMin,
    required this.priceMax,
    required this.openingHours,
    required this.imageAsset,
    this.imageCredit = '',
    this.imageIllustrative = false,
    this.illustrationAsset = '',
    this.personalCategory,
    this.googlePlaceId = '',
    this.sourceUrl = '',
    this.sourceLabel = '',
    this.photoPageUrl = '',
    this.photoImageUrl = '',
    this.photoLicenseUrl = '',
    this.visitNote = '',
    this.verifiedAt = '',
    this.priceKnown = true,
    this.priceSourceUrl = '',
    this.priceNote = '',
    this.mapsUrl = '',
    this.coordinates,
    this.googleRating,
    this.googleReviewCount,
    this.googleRatingCheckedAt,
    this.googleRatingSourceUrl = '',
    this.directoryRating,
  });

  final String id;
  final String name;
  final String area;
  final String address;
  final String description;
  final String atmosphere;
  final List<StudyMode> studyModes;

  /// Catatan kecocokan per aktivitas, misalnya untuk "fokus" atau "diskusi".
  final Map<StudyMode, String> modeNotes;

  final List<String> facilities;
  final int priceMin;
  final int priceMax;
  final String openingHours;
  final String imageAsset;
  final String imageCredit;
  final bool imageIllustrative;
  final String illustrationAsset;
  final PersonalPlaceCategory? personalCategory;
  final String googlePlaceId;
  final String sourceUrl;
  final String sourceLabel;
  final String photoPageUrl;
  final String photoImageUrl;
  final String photoLicenseUrl;
  final String visitNote;
  final String verifiedAt;
  final bool priceKnown;
  final String priceSourceUrl;
  final String priceNote;
  final String mapsUrl;
  final ({double latitude, double longitude})? coordinates;
  final double? googleRating;
  final int? googleReviewCount;
  final DateTime? googleRatingCheckedAt;
  final String googleRatingSourceUrl;
  final PublicPlaceRating? directoryRating;

  PublicPlaceRating? get publicRating {
    final score = googleRating;
    if (score == null) return directoryRating;
    return (
      score: score,
      count: googleReviewCount,
      provider: 'Google Maps',
      checkedAt: googleRatingCheckedAt,
      sourceUrl: googleRatingSourceUrl,
    );
  }

  bool get isPublished => sourceUrl.isNotEmpty;
  bool get isCafe => personalCategory == null
      ? facilities.contains('kopi')
      : personalCategory == PersonalPlaceCategory.cafe;
  bool get hasPhoto =>
      imageAsset.isNotEmpty ||
      photoImageUrl.isNotEmpty ||
      illustrationAsset.isNotEmpty;

  factory Place.fromJson(Map<String, dynamic> json) {
    final modes = <StudyMode>[];
    final rawModes = json['studyModes'];
    if (rawModes is List) {
      for (final value in rawModes) {
        if (value is! String) continue;
        final mode = StudyMode.fromJson(value);
        if (mode != null) modes.add(mode);
      }
    }

    final notes = <StudyMode, String>{};
    final rawNotes = json['modeNotes'];
    if (rawNotes is Map) {
      rawNotes.forEach((key, value) {
        final mode = key is String ? StudyMode.fromJson(key) : null;
        if (mode != null && value is String) notes[mode] = value;
      });
    }

    final facilityIds = <String>[];
    final rawFacilities = json['facilities'];
    if (rawFacilities is List) {
      for (final value in rawFacilities) {
        if (value is String && Facility.byId(value) != null) {
          facilityIds.add(value);
        }
      }
    }

    final rating = json['googleRating'];
    final reviews = json['googleReviewCount'];
    final latitude = json['latitude'];
    final longitude = json['longitude'];
    return Place(
      id: _string(json['id'], ''),
      name: _string(json['name'], 'Tanpa nama'),
      area: _string(json['area'], ''),
      address: _string(json['address'], ''),
      description: _string(json['description'], ''),
      atmosphere: _string(json['atmosphere'], ''),
      studyModes: modes,
      modeNotes: notes,
      facilities: facilityIds,
      priceMin: _int(json['priceMin']),
      priceMax: _int(json['priceMax']),
      priceSourceUrl: _string(json['priceSourceUrl'], ''),
      priceNote: _string(json['priceNote'], ''),
      openingHours: _string(json['openingHours'], ''),
      imageAsset: _string(json['imageAsset'], ''),
      imageCredit: _string(json['imageCredit'], ''),
      imageIllustrative: json['imageIllustrative'] == true,
      illustrationAsset: _string(json['illustrationAsset'], ''),
      personalCategory: PersonalPlaceCategory.fromJson(
        json['personalCategory'],
      ),
      googlePlaceId: _string(json['googlePlaceId'], ''),
      sourceUrl: _string(json['sourceUrl'], ''),
      sourceLabel: _string(json['sourceLabel'], ''),
      photoPageUrl: _string(json['photoPageUrl'], ''),
      photoImageUrl: _httpsPhotoUrl(json['photoImageUrl']),
      photoLicenseUrl: _httpsPhotoUrl(json['photoLicenseUrl']),
      visitNote: _string(json['visitNote'], ''),
      verifiedAt: _string(json['verifiedAt'], ''),
      mapsUrl: _string(json['mapsUrl'], ''),
      coordinates:
          latitude is num &&
              longitude is num &&
              latitude >= -90 &&
              latitude <= 90 &&
              longitude >= -180 &&
              longitude <= 180
          ? (latitude: latitude.toDouble(), longitude: longitude.toDouble())
          : null,
      googleRating: rating is num && rating >= 1 && rating <= 5
          ? rating.toDouble()
          : null,
      googleReviewCount: reviews is int && reviews > 0 ? reviews : null,
      googleRatingCheckedAt: DateTime.tryParse(
        _string(json['googleRatingCheckedAt'], ''),
      ),
      googleRatingSourceUrl: _httpsPhotoUrl(json['googleRatingSourceUrl']),
      directoryRating: _parseDirectoryRating(json['directoryRating']),
      priceKnown:
          json['sourceUrl'] == null ||
          (json['priceMin'] is int &&
              json['priceMax'] is int &&
              _int(json['priceMin']) >= 0 &&
              _int(json['priceMax']) >= _int(json['priceMin'])),
    );
  }

  static PublicPlaceRating? _parseDirectoryRating(Object? value) {
    if (value is! Map) return null;
    final score = value['score'];
    final count = value['count'];
    final provider = _string(value['provider'], '');
    final sourceUrl = _httpsPhotoUrl(value['sourceUrl']);
    final checkedAt = DateTime.tryParse(_string(value['checkedAt'], ''));
    if (score is! num ||
        !score.isFinite ||
        score < 1 ||
        score > 5 ||
        count is! int ||
        count < 1 ||
        provider.isEmpty ||
        sourceUrl.isEmpty ||
        checkedAt == null) {
      return null;
    }
    return (
      score: score.toDouble(),
      count: count,
      provider: provider,
      checkedAt: checkedAt,
      sourceUrl: sourceUrl,
    );
  }

  static String _string(Object? value, String fallback) =>
      value is String && value.trim().isNotEmpty ? value.trim() : fallback;

  static String _httpsPhotoUrl(Object? value) {
    final url = _string(value, '');
    final uri = Uri.tryParse(url);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty
        ? url
        : '';
  }

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Ringkasan biaya, misalnya "Gratis" atau "Rp15.000–35.000".
  String get priceLabel {
    if (!priceKnown) return 'Biaya belum tersedia';
    if (priceMin <= 0 && priceMax <= 0) return 'Gratis';
    if (priceMin <= 0) return 'Gratis–${_rupiah(priceMax)}';
    if (priceMin == priceMax) return _rupiah(priceMin);
    return '${_rupiah(priceMin)}–${_rupiah(priceMax, withPrefix: false)}';
  }

  /// Harga kafe yang dapat ditampilkan, tanpa label biaya untuk tempat gratis.
  String? get cafePriceLabel {
    if (!facilities.contains('kopi') || !priceKnown || priceMax <= 0) {
      return null;
    }
    if (priceMin <= 0 || priceMin == priceMax) return priceLabel;
    return '${_rupiah(priceMin)}–${_rupiah(priceMax)}';
  }

  /// Nilai biaya untuk pengurutan termurah. Tempat gratis mendapat nilai 0.
  int get priceForSorting =>
      priceKnown ? (priceMin <= 0 ? 0 : priceMin) : 0x7fffffff;

  List<Facility> get facilityObjects => facilities
      .map(Facility.byId)
      .whereType<Facility>()
      .toList(growable: false);

  bool supports(StudyMode mode) => studyModes.contains(mode);

  String? noteFor(StudyMode mode) => modeNotes[mode];

  /// Kata kunci pencarian mencakup nama, area, dan alamat contoh.
  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) ||
        area.toLowerCase().contains(q) ||
        address.toLowerCase().contains(q);
  }

  /// Alasan singkat yang benar-benar berasal dari atribut tempat, bukan karangan.
  String get reason {
    if (isPublished && modeNotes.isNotEmpty) return modeNotes.values.first;
    final parts = <String>[];
    if (facilities.contains('ruang_tenang')) {
      parts.add('area tenang');
    } else if (atmosphere.isNotEmpty) {
      parts.add(atmosphere.toLowerCase());
    }
    if (facilities.contains('stopkontak')) parts.add('tersedia stopkontak');
    if (parts.isEmpty && facilities.isNotEmpty) {
      parts.add('fasilitas ${facilityObjects.first.label.toLowerCase()}');
    }
    if (parts.isEmpty) return priceLabel;
    final sentence = parts.join(', ');
    return '${sentence[0].toUpperCase()}${sentence.substring(1)}.';
  }

  static String _rupiah(int value, {bool withPrefix = true}) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return withPrefix ? 'Rp$buffer' : buffer.toString();
  }
}

enum PersonalPlaceCategory {
  cafe('Kedai kopi', 'catalog/illustration-daylight-cafe.webp'),
  library('Perpustakaan', 'catalog/illustration-library-campus.webp'),
  coworking('Coworking space', 'coworking_light.jpg'),
  reading('Taman baca', 'catalog/illustration-pos-baca.webp'),
  discussion('Ruang diskusi', 'coworking_group.jpg'),
  restaurant('Rumah makan', 'catalog/illustration-pecel-soto.webp');

  const PersonalPlaceCategory(this.label, this._asset);

  final String label;
  final String _asset;

  String get illustrationAsset => 'assets/images/$_asset';

  static PersonalPlaceCategory? fromJson(Object? value) {
    for (final category in values) {
      if (category.name == value) return category;
    }
    return null;
  }
}
