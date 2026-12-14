import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sela/app.dart';
import 'package:sela/data/place_repository.dart';
import 'package:sela/data/study_planner.dart';
import 'package:sela/models/facility.dart';
import 'package:sela/models/place.dart';
import 'package:sela/pages/home_page.dart';
import 'package:sela/pages/place_detail_page.dart';
import 'package:sela/pages/places_page.dart';
import 'package:sela/theme/app_theme.dart';
import 'package:sela/widgets/filter_chips.dart';
import 'package:sela/widgets/place_card.dart';

Place _place({
  required String id,
  required String name,
  required String area,
  List<String> modes = const ['fokus'],
  List<String> facilities = const ['wifi'],
  int priceMin = 10000,
  int priceMax = 20000,
  double? latitude,
  double? longitude,
}) {
  return Place.fromJson({
    'id': id,
    'name': name,
    'area': area,
    'address': 'Jl. $area No. 1',
    'description': 'Deskripsi untuk $name.',
    'atmosphere': 'Tenang',
    'studyModes': modes,
    'modeNotes': {'fokus': 'Meja dekat jendela.'},
    'facilities': facilities,
    'priceMin': priceMin,
    'priceMax': priceMax,
    'openingHours': '08.00–20.00 (contoh)',
    'latitude': latitude,
    'longitude': longitude,
    'imageAsset': 'assets/images/reading_room.jpg',
  });
}

final _places = [
  _place(
    id: '1',
    name: 'Ruang Arunika',
    area: 'Lowokwaru',
    priceMin: 0,
    priceMax: 0,
  ),
  _place(
    id: '2',
    name: 'Kopi Teduh',
    area: 'Sigura-gura',
    modes: ['fokus', 'diskusi'],
    facilities: ['wifi', 'stopkontak', 'kopi'],
  ),
  _place(
    id: '3',
    name: 'Studio Kolaborasi',
    area: 'Soekarno Hatta',
    modes: ['diskusi'],
    facilities: ['wifi', 'meja_besar'],
    priceMin: 20000,
    priceMax: 45000,
  ),
];

Widget _wrap(Widget child, StudyPlanner planner) => MaterialApp(
  theme: buildSelaTheme(),
  home: child,
  builder: (_, routes) => PlannerScope(planner: planner, child: routes!),
);

/// Layar uji dibuat cukup tinggi agar seluruh isi halaman terbangun tanpa
/// perlu menggulir. Pengujian overflow memakai ukuran layar sendiri.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(600, 1400),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final planner = StudyPlanner();
  addTearDown(planner.dispose);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('sela/planner');
  messenger.setMockMethodCallHandler(channel, (call) async {
    return call.method == 'reminders' ? '{}' : null;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  await tester.pumpWidget(_wrap(child, planner));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('harga kafe tetap tersedia ketika membuka detail dari beranda', (
    tester,
  ) async {
    await _pump(tester, HomePage(places: _places, dataNote: ''));

    final cafe = find.widgetWithText(FeaturedPlaceCard, 'Kopi Teduh');
    expect(
      find.descendant(of: cafe, matching: find.text('Rp10.000–Rp20.000')),
      findsNothing,
    );
    await tester.tap(find.text('Kopi Teduh'));
    await tester.pumpAndSettle();
    expect(find.text('Rp10.000–Rp20.000'), findsOneWidget);
  });

  testWidgets('ilustrasi memenuhi lebar gambar pada kartu beranda', (
    tester,
  ) async {
    final place = Place.fromJson({
      'name': 'Kafe Uji',
      'illustrationAsset': 'assets/images/catalog/terrace.webp',
    });

    await _pump(
      tester,
      Scaffold(
        body: Center(
          child: SizedBox(
            width: 168,
            child: FeaturedPlaceCard(place: place, onTap: () {}),
          ),
        ),
      ),
    );

    final photo = find.byType(PlaceImage);
    final image = find.descendant(of: photo, matching: find.byType(Image));
    expect(tester.getSize(image), tester.getSize(photo));
    expect(find.text('Ilustrasi'), findsOneWidget);
  });

  testWidgets('detail tempat gratis melewati baris kisaran biaya', (
    tester,
  ) async {
    await _pump(tester, PlaceDetailPage(place: _places[0], dataNote: ''));

    expect(find.text('Kisaran biaya'), findsNothing);
    expect(find.text('Jam buka'), findsOneWidget);
  });

  testWidgets('pengingat bisa dimulai dari detail tempat', (tester) async {
    await _pump(tester, PlaceDetailPage(place: _places[1], dataNote: ''));

    await tester.tap(find.text('Atur pengingat'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih tanggal belajar'), findsOneWidget);
  });

  testWidgets('pilihan kawasan menyaring beranda dan diteruskan ke Jelajah', (
    tester,
  ) async {
    await _pump(tester, HomePage(places: _places, dataNote: ''));

    await tester.tap(find.byType(AreaPicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sigura-gura').last);
    await tester.pumpAndSettle();

    expect(find.text('1 tempat ditemukan'), findsOneWidget);
    expect(
      find.widgetWithText(FeaturedPlaceCard, 'Kopi Teduh'),
      findsOneWidget,
    );
    await tester.tap(find.text('Lihat semua'));
    await tester.pumpAndSettle();
    expect(find.byType(PlacesPage), findsOneWidget);
    expect(find.text('1 tempat ditemukan'), findsOneWidget);
    expect(find.widgetWithText(PlaceCard, 'Kopi Teduh'), findsOneWidget);
    expect(find.widgetWithText(PlaceCard, 'Studio Kolaborasi'), findsNothing);
  });

  testWidgets('filter Beranda menyaring pin Peta dan pin membuka detail', (
    tester,
  ) async {
    final places = [
      _place(
        id: 'map-cafe',
        name: 'Kopi Uji',
        area: 'Gading Kasri',
        facilities: ['kopi'],
        latitude: -7.967296,
        longitude: 112.6155925,
      ),
      _place(
        id: 'map-library',
        name: 'Perpustakaan Uji',
        area: 'Dinoyo',
        latitude: -7.9360218,
        longitude: 112.6067556,
      ),
    ];
    await _pump(tester, HomePage(places: places, dataNote: ''));
    await tester.tap(find.text('Kafe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Peta'));
    await tester.pumpAndSettle();

    expect(find.text('Peta tempat belajar'), findsOneWidget);
    expect(find.byTooltip('Pilih Kopi Uji'), findsOneWidget);
    expect(find.byTooltip('Pilih Perpustakaan Uji'), findsNothing);
    await tester.tap(find.byTooltip('Pilih Kopi Uji'));
    await tester.pumpAndSettle();
    expect(find.text('1 lokasi di peta'), findsOneWidget);
    final coffee = find.byKey(const ValueKey('map-result-map-cafe'));
    expect(coffee, findsOneWidget);
    expect(find.byKey(const ValueKey('map-result-map-library')), findsNothing);
    expect(tester.widget<ListTile>(coffee).selected, isTrue);
    await tester.ensureVisible(coffee);
    await tester.tap(coffee);
    await tester.pumpAndSettle();
    expect(find.byType(PlaceDetailPage), findsOneWidget);
  });

  testWidgets('Profil dari header punya pengaturan dan sesi demo terpisah', (
    tester,
  ) async {
    const channel = MethodChannel('sela/profile');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'read' => {'notificationEnabled': true, 'version': '1.6.0'},
        'openNotificationSettings' => true,
        _ => null,
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await _pump(tester, HomePage(places: _places, dataNote: ''));
    expect(find.text('Profil'), findsNothing);
    await tester.tap(find.byTooltip('Buka profil'));
    await tester.pumpAndSettle();
    expect(find.text('Privasi & data'), findsOneWidget);
    expect(find.text('Tentang Sela'), findsOneWidget);
    expect(find.text('Aktif · Buka pengaturan Android'), findsOneWidget);

    await tester.tap(find.text('Masuk untuk demo'));
    await tester.pumpAndSettle();
    expect(find.text('Akun demo'), findsOneWidget);
    await tester.tap(find.text('Edit profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Pengguna Uji');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengguna Uji'), findsOneWidget);
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk untuk demo'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tempat belajar'), findsOneWidget);
  });

  testWidgets('pin 15 lokasi memisahkan Dinoyo dari kawasan lain', (
    tester,
  ) async {
    final places = [
      for (final (area, count) in [
        ('Dinoyo', 5),
        ('Soekarno Hatta', 6),
        ('Tlogomas', 4),
      ])
        for (var i = 1; i <= count; i++)
          _place(
            id: '$area-$i',
            name: 'Tempat $area $i',
            area: area,
            latitude: -7.945,
            longitude: 112.605 + i * 0.00001,
          ),
    ];
    await _pump(tester, HomePage(places: places, dataNote: ''));
    await tester.tap(find.text('Peta'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Pilih dari 15 lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('15 lokasi berdekatan di 3 kawasan'), findsOneWidget);
    final dinoyo = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.widgetWithText(ListTile, 'Dinoyo'),
    );
    expect(
      find.descendant(of: dinoyo, matching: find.text('5 lokasi di pin ini')),
      findsOneWidget,
    );
    await tester.tap(dinoyo);
    await tester.pumpAndSettle();

    expect(find.text('5 lokasi di peta · Dinoyo'), findsOneWidget);
    expect(find.byTooltip('Pilih dari 15 lokasi'), findsNothing);
    await tester.tap(find.byTooltip('Pilih dari 5 lokasi'));
    await tester.pumpAndSettle();
    expect(find.text('5 lokasi di Dinoyo'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(ListTile, 'Tempat Dinoyo 1'),
      ),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(ListTile, 'Tempat Soekarno Hatta 1'),
      findsNothing,
    );
    expect(find.widgetWithText(ListTile, 'Tempat Tlogomas 1'), findsNothing);
  });

  testWidgets('muat ulang katalog REST dan tampilkan hasilnya di Jelajah', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 1100);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel = MethodChannel('sela/planner');
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    var name = 'Tempat awal';
    var offline = false;
    var requests = 0;
    Completer<void>? nextResponse;
    final repo = PlaceRepository(
      apiBaseUrl: 'http://localhost:8732',
      client: MockClient((_) async {
        requests++;
        if (nextResponse case final gate?) await gate.future;
        if (offline) return http.Response('{}', 503);
        return http.Response(
          '{"places":[{"id":"malang-uji","name":"$name","area":"Dinoyo",'
          '"sourceUrl":"https://example.com/"}]}',
          200,
        );
      }),
    );
    await tester.pumpWidget(SelaApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Tempat awal'), findsOneWidget);

    name = 'Tempat terbaru';
    await tester.tap(find.text('Jelajah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muat ulang katalog'));
    await tester.pumpAndSettle();
    expect(find.text('Tempat terbaru'), findsOneWidget);
    expect(find.text('Tempat awal'), findsNothing);

    offline = true;
    await tester.tap(find.text('Muat ulang katalog'));
    await tester.pumpAndSettle();
    expect(
      find.text('Gagal memuat katalog. Server katalog mengembalikan HTTP 503.'),
      findsOneWidget,
    );
    expect(find.text('Tersimpan'), findsOneWidget);
    offline = false;
    await tester.tap(find.text('Muat ulang katalog'));
    await tester.pumpAndSettle();
    expect(find.text('Tempat terbaru'), findsOneWidget);

    final previousRequests = requests;
    final gate = Completer<void>();
    nextResponse = gate;
    await tester.tap(find.text('Muat ulang katalog'));
    await tester.pump();

    expect(find.text('Sedang memuat katalog…'), findsOneWidget);
    expect(requests, previousRequests + 1);
    final reload = find.ancestor(
      of: find.text('Muat ulang katalog'),
      matching: find.byWidgetPredicate((widget) => widget is TextButton),
    );
    expect(tester.widget<TextButton>(reload).onPressed, isNull);

    gate.complete();
    nextResponse = null;
    await tester.pumpAndSettle();
    expect(
      find.text('Katalog berhasil dimuat ulang. 1 tempat tersedia.'),
      findsOneWidget,
    );
    expect(tester.widget<TextButton>(reload).onPressed, isNotNull);

    offline = true;
    await tester.tap(find.text('Muat ulang katalog'));
    await tester.pumpAndSettle();
    expect(
      find.text('Gagal memuat katalog. Server katalog mengembalikan HTTP 503.'),
      findsOneWidget,
    );
    expect(tester.widget<TextButton>(reload).onPressed, isNotNull);
  });

  testWidgets('simpan dan keluarkan tempat melalui halaman baru', (
    tester,
  ) async {
    await _pump(tester, HomePage(places: _places, dataNote: 'Data contoh.'));
    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tempat tersimpan'), findsOneWidget);

    await tester.tap(find.text('Jelajahi tempat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kopi Teduh'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Simpan tempat'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Teduh'), findsOneWidget);
    await tester.tap(find.text('Kopi Teduh'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus dari simpanan'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada tempat tersimpan'), findsOneWidget);
  });

  testWidgets('tempat pribadi yang diubah tersedia dalam pencarian', (
    tester,
  ) async {
    await _pump(tester, PlacesPage(places: _places, dataNote: 'Data contoh.'));
    await tester.tap(find.byTooltip('Tambah tempat pribadi'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Ruang Belajar Uji');
    await tester.enterText(fields.at(1), 'Malang');
    await tester.enterText(fields.at(2), '09.00–17.00');
    await tester.enterText(fields.at(3), '12000');
    await tester.ensureVisible(find.text('Jenis tempat'));
    await tester.tap(find.text('Jenis tempat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ruang diskusi').last);
    await tester.pumpAndSettle();
    final findPhoto = find.text('Cari foto tempat');
    await tester.ensureVisible(findPhoto);
    await tester.tap(findPhoto);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Ilustrasi sesuai jenis tempat ditampilkan'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Simpan tempat pribadi'));
    await tester.tap(find.text('Simpan tempat pribadi'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Ruang Belajar Uji');
    await tester.pumpAndSettle();
    expect(find.text('1 tempat ditemukan'), findsOneWidget);
    expect(find.text('Termasuk 1 tempat pribadi'), findsOneWidget);
    expect(find.text('Data contoh.'), findsNothing);
    await tester.tap(find.widgetWithText(PlaceCard, 'Ruang Belajar Uji'));
    await tester.pumpAndSettle();
    expect(find.text('09.00–17.00'), findsOneWidget);
    final photo = tester.widget<PlaceImage>(find.byType(PlaceImage));
    expect(photo.place.personalCategory, PersonalPlaceCategory.discussion);
    expect(photo.place.illustrationAsset, 'assets/images/coworking_group.jpg');
    await tester.tap(find.byTooltip('Edit tempat pribadi'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(2), '10.00–17.00');
    await tester.ensureVisible(find.text('Simpan tempat pribadi'));
    await tester.tap(find.text('Simpan tempat pribadi'));
    await tester.pumpAndSettle();
    expect(find.text('10.00–17.00'), findsOneWidget);
  });

  group('Halaman beranda', () {
    testWidgets('Beranda dapat digulir melewati tiga pilihan pertama', (
      tester,
    ) async {
      final places = [
        for (var index = 1; index <= 12; index++)
          _place(
            id: 'scroll-place-$index',
            name: 'Tempat Uji $index',
            area: 'Dinoyo',
            priceMin: index * 1000,
          ),
      ];
      await _pump(
        tester,
        HomePage(places: places, dataNote: ''),
        size: const Size(390, 760),
      );

      final lastPlace = find.text('Tempat Uji 12');
      expect(find.byType(FeaturedPlaceCard), findsNWidgets(2));
      final scrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(
        lastPlace.hitTestable(),
        200,
        scrollable: scrollable,
      );
      await tester.tap(lastPlace);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceDetailPage), findsOneWidget);
      expect(lastPlace, findsOneWidget);
    });

    testWidgets('menampilkan identitas, pencarian, dan rekomendasi', (
      tester,
    ) async {
      await _pump(tester, HomePage(places: _places, dataNote: 'Data contoh.'));

      expect(find.text('Sela'), findsOneWidget);
      expect(find.text('Mau nugas\ndi mana?'), findsOneWidget);
      expect(find.text('Ruang Arunika'), findsOneWidget);
      expect(find.text('Data contoh.'), findsOneWidget);
      expect(find.byType(FeaturedPlaceCard), findsNWidgets(2));
      expect(find.byType(PlaceCard), findsOneWidget);
    });

    testWidgets('kata kunci pencarian membuka daftar dengan hasil tersaring', (
      tester,
    ) async {
      await _pump(tester, HomePage(places: _places, dataNote: 'Data contoh.'));

      await tester.enterText(find.byType(TextField).first, 'kopi');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.byType(PlacesPage), findsOneWidget);
      expect(find.text('Kopi Teduh'), findsOneWidget);
      expect(find.text('Ruang Arunika'), findsNothing);
      expect(find.text('1 tempat ditemukan'), findsOneWidget);
    });

    testWidgets('tab kebutuhan menyaring katalog di beranda', (tester) async {
      await _pump(tester, HomePage(places: _places, dataNote: 'Data contoh.'));

      await tester.tap(find.text('Diskusi kelompok').first);
      await tester.pumpAndSettle();

      expect(find.byType(PlacesPage), findsNothing);
      expect(find.text('2 tempat ditemukan'), findsOneWidget);
      expect(find.text('Ruang Arunika'), findsNothing);
    });

    testWidgets('tombol Lihat semua membuka daftar tanpa filter', (
      tester,
    ) async {
      await _pump(tester, HomePage(places: _places, dataNote: 'Data contoh.'));

      await tester.tap(find.text('Lihat semua'));
      await tester.pumpAndSettle();

      expect(find.byType(PlacesPage), findsOneWidget);
      expect(find.text('3 tempat ditemukan'), findsOneWidget);
    });
  });

  group('Halaman daftar', () {
    testWidgets('bookmark pada baris tersinkron dengan halaman detail', (
      tester,
    ) async {
      await _pump(
        tester,
        PlacesPage(places: _places, dataNote: 'Data contoh.'),
      );

      await tester.tap(find.byTooltip('Simpan tempat: Kopi Teduh'));
      await tester.pumpAndSettle();
      expect(find.byType(PlacesPage), findsOneWidget);
      expect(find.byTooltip('Hapus dari simpanan: Kopi Teduh'), findsOneWidget);

      await tester.tap(find.text('Kopi Teduh'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Hapus dari simpanan'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Simpan tempat: Kopi Teduh'), findsOneWidget);
    });

    testWidgets('memilih kartu membuka detail tempat yang benar', (
      tester,
    ) async {
      await _pump(
        tester,
        PlacesPage(places: _places, dataNote: 'Data contoh.'),
      );

      await tester.tap(find.text('Kopi Teduh'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaceDetailPage), findsOneWidget);
      expect(find.text('Jl. Sigura-gura No. 1'), findsOneWidget);
      expect(find.text('Deskripsi untuk Kopi Teduh.'), findsOneWidget);
    });

    testWidgets('kembali dari detail mempertahankan kata kunci dan filter', (
      tester,
    ) async {
      await _pump(
        tester,
        PlacesPage(places: _places, dataNote: 'Data contoh.'),
      );

      await tester.enterText(find.byType(TextField).first, 'kopi');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nugas mandiri'));
      await tester.pumpAndSettle();

      expect(find.text('1 tempat ditemukan'), findsOneWidget);

      await tester.tap(find.text('Kopi Teduh'));
      await tester.pumpAndSettle();
      expect(find.byType(PlaceDetailPage), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.byType(PlacesPage), findsOneWidget);
      expect(find.text('1 tempat ditemukan'), findsOneWidget);
      expect(find.text('Kopi Teduh'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField).first);
      expect(field.controller?.text, 'kopi');
    });

    testWidgets('hasil kosong menampilkan penjelasan dan tombol hapus filter', (
      tester,
    ) async {
      await _pump(
        tester,
        PlacesPage(places: _places, dataNote: 'Data contoh.'),
      );

      await tester.enterText(find.byType(TextField).first, 'tidak-ada');
      await tester.pumpAndSettle();

      expect(find.text('Belum ada tempat yang cocok'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus filter'));
      await tester.pumpAndSettle();

      expect(find.text('3 tempat ditemukan'), findsOneWidget);
    });

    testWidgets('pengurutan biaya terendah mengubah urutan kartu', (
      tester,
    ) async {
      await _pump(
        tester,
        PlacesPage(places: _places, dataNote: 'Data contoh.'),
      );

      await tester.tap(find.text('Rekomendasi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Biaya terendah').last);
      await tester.pumpAndSettle();

      final cards = tester
          .widgetList<PlaceCard>(find.byType(PlaceCard))
          .toList();
      expect(cards.first.place.name, 'Ruang Arunika');
    });

    testWidgets(
      'memilih fasilitas menyaring hasil dan menghapus filter mengembalikannya',
      (tester) async {
        await _pump(
          tester,
          PlacesPage(places: _places, dataNote: 'Data contoh.'),
        );

        await tester.tap(find.text('Fasilitas'));
        await tester.pumpAndSettle();
        final mejaBesarChip = find.descendant(
          of: find.byType(FacilityChips),
          matching: find.text(Facility.byId('meja_besar')!.label),
        );
        await tester.tap(mejaBesarChip);
        await tester.pumpAndSettle();

        expect(find.text('1 tempat ditemukan'), findsOneWidget);
        expect(find.text('Studio Kolaborasi'), findsOneWidget);

        await tester.tap(find.text('Hapus filter'));
        await tester.pumpAndSettle();
        expect(find.text('3 tempat ditemukan'), findsOneWidget);
      },
    );
  });

  group('Halaman detail', () {
    testWidgets('foto daring gagal tetap menampilkan ilustrasi lokal', (
      tester,
    ) async {
      const asset = 'assets/images/catalog/terrace.webp';
      final place = Place.fromJson({
        'id': 'malang-uji-ilustrasi',
        'name': 'Kedai untuk uji ilustrasi',
        'area': 'Penanggungan',
        'sourceUrl': 'https://example.com/kedai',
        'photoImageUrl': 'https://example.com/foto.jpg',
        'illustrationAsset': asset,
      });

      await _pump(tester, PlaceDetailPage(place: place, dataNote: ''));
      await tester.runAsync(() async {
        await precacheImage(
          NetworkImage(place.photoImageUrl),
          tester.element(find.byType(PlaceImage)),
          onError: (_, _) {},
        );
      });
      await tester.pumpAndSettle();
      expect(find.text('Ilustrasi'), findsOneWidget);
      expect(find.text('Foto belum tersedia'), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image && widget.image == const AssetImage(asset),
        ),
        findsOneWidget,
      );
    });

    testWidgets('tautan galeri tetap tersedia saat foto belum ada', (
      tester,
    ) async {
      const gallery = 'https://example.com/galeri-kedai';
      const channel = MethodChannel('sela/links');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final opened = <String>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        opened.add(call.arguments as String);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final place = Place.fromJson({
        'id': 'malang-uji-galeri',
        'name': 'Kedai untuk uji galeri',
        'area': 'Jatimulyo',
        'sourceUrl': 'https://example.com/kedai',
        'photoPageUrl': gallery,
        'description': 'Deskripsi khusus kedai.',
        'visitNote': 'Tanyakan meja di dalam ruang.',
        'latitude': -7.9476084,
        'longitude': 112.6202459,
      });

      await _pump(tester, PlaceDetailPage(place: place, dataNote: ''));
      expect(find.text('Foto belum tersedia'), findsOneWidget);
      expect(find.text('Peta lokasi'), findsNothing);
      expect(find.text('Deskripsi khusus kedai.'), findsOneWidget);
      expect(find.text('Sebelum datang'), findsOneWidget);
      expect(find.text('Cocok untuk'), findsNothing);
      await tester.tap(find.text('Lihat foto lokasi'));
      await tester.pumpAndSettle();
      expect(opened, [gallery]);
    });

    testWidgets(
      'rating bertanggal dan tautan pengelola tersedia tanpa biaya dan jam',
      (tester) async {
        const maps =
            'https://www.google.com/maps/search/?api=1&query=Tempat+Uji';
        const source = 'https://example.com/tempat-uji';
        final place = Place.fromJson({
          'id': 'malang-uji-detail',
          'name': 'Tempat Uji',
          'area': 'Dinoyo',
          'sourceUrl': source,
          'mapsUrl': maps,
          'googleRating': 4.8,
          'googleReviewCount': 21,
          'googleRatingCheckedAt': '2026-11-22',
        });
        const channel = MethodChannel('sela/links');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        final opened = <String>[];
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'openHttps');
          opened.add(call.arguments as String);
          return true;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

        await _pump(tester, PlaceDetailPage(place: place, dataNote: ''));

        expect(find.text('4,8 / 5 · 21 ulasan'), findsOneWidget);
        expect(find.textContaining('Dicek '), findsOneWidget);
        expect(find.text('Kisaran biaya'), findsNothing);
        expect(find.text('Jam buka'), findsNothing);
        expect(
          find.text('Konfirmasi biaya dan jam buka ke pengelola.'),
          findsOneWidget,
        );
        await tester.tap(find.text('Lihat ulasan di Google Maps'));
        await tester.pumpAndSettle();
        final sourceLink = find.text('Cek info pengelola');
        await tester.ensureVisible(sourceLink);
        await tester.tap(sourceLink);
        await tester.pumpAndSettle();
        expect(opened, [maps, source]);
      },
    );

    testWidgets('menampilkan informasi lengkap tempat', (tester) async {
      await _pump(
        tester,
        PlaceDetailPage(place: _places[2], dataNote: 'Data contoh.'),
      );

      expect(find.text('Studio Kolaborasi'), findsOneWidget);
      expect(find.text('Soekarno Hatta'), findsOneWidget);
      expect(find.text('Rp20.000–45.000'), findsOneWidget);
      expect(find.text('Diskusi kelompok'), findsOneWidget);
      expect(find.text('Data contoh.'), findsOneWidget);
    });
  });

  group('Ketahanan tampilan', () {
    testWidgets('tidak overflow pada layar ponsel kecil dengan teks besar', (
      tester,
    ) async {
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            devicePixelRatio: 1.0,
            textScaler: TextScaler.linear(1.6),
          ),
          child: PlacesPage(
            places: _places,
            dataNote: 'Data contoh panjang untuk menguji pembungkusan teks pada layar sempit.',
          ),
        ),
        size: const Size(320, 568),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('tidak overflow pada layar lebar dengan teks besar', (
      tester,
    ) async {
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(
            size: Size(1024, 768),
            devicePixelRatio: 1.0,
            textScaler: TextScaler.linear(1.3),
          ),
          child: HomePage(places: _places, dataNote: 'Data contoh.'),
        ),
        size: const Size(1024, 768),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('detail tetap terbaca pada layar sempit', (tester) async {
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 568),
            devicePixelRatio: 1.0,
            textScaler: TextScaler.linear(1.5),
          ),
          child: PlaceDetailPage(place: _places[1], dataNote: 'Data contoh.'),
        ),
        size: const Size(320, 568),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Kopi Teduh'), findsOneWidget);
    });

    testWidgets('beranda tidak overflow pada layar sempit dengan teks besar', (
      tester,
    ) async {
      await _pump(
        tester,
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            devicePixelRatio: 1.0,
            textScaler: TextScaler.linear(1.5),
          ),
          child: HomePage(places: _places, dataNote: 'Data contoh panjang.'),
        ),
        size: const Size(320, 640),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
