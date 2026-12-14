import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/data/study_planner.dart';
import 'package:sela/models/place.dart';
import 'package:sela/pages/home_page.dart';
import 'package:sela/pages/saved_places_page.dart';
import 'package:sela/theme/app_theme.dart';
import 'package:sela/widgets/place_card.dart';

final _places = [
  Place.fromJson({
    'id': 'library',
    'name': 'Perpustakaan Pusat UMM',
    'area': 'Tlogomas',
    'sourceUrl': 'https://example.org/library',
    'modeNotes': {
      'fokus': 'Ruang baca dan koleksi referensi di tiga lantai kampus.',
    },
    'googleRating': 4.7,
    'googleReviewCount': 163,
  }),
  Place.fromJson({
    'id': 'cafe',
    'name': 'Fore Coffee',
    'area': 'Tlogomas',
    'facilities': ['kopi'],
    'priceMin': 20000,
    'priceMax': 35000,
    'googleRating': 4.5,
    'googleReviewCount': 79,
  }),
];

Future<StudyPlanner> _pump(
  WidgetTester tester,
  Widget child, {
  double scale = 1,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  const channel = MethodChannel('sela/planner');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(channel, (_) async => null);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final planner = StudyPlanner();
  addTearDown(planner.dispose);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSelaTheme(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(390, 1600),
          textScaler: TextScaler.linear(scale),
        ),
        child: child,
      ),
      builder: (context, child) =>
          PlannerScope(planner: planner, child: child!),
    ),
  );
  await tester.pumpAndSettle();
  return planner;
}

void main() {
  testWidgets('directory ratings show their own source in Beranda', (
    tester,
  ) async {
    final place = Place.fromJson({
      'id': 'kopibean',
      'name': 'KOPIBEAN',
      'directoryRating': {
        'score': 5,
        'count': 1,
        'provider': 'DekatLokasi',
        'checkedAt': '2026-12-11',
        'sourceUrl': 'https://dekatlokasi.com/usaha/kopibean/',
      },
    });
    await _pump(tester, HomePage(places: [place], dataNote: ''));

    expect(
      find.text('★ 5,0 · 1 ulasan · DekatLokasi', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('(contoh)', findRichText: true), findsNothing);
  });

  testWidgets('recommended cards align ratings and content at equal sizes', (
    tester,
  ) async {
    await _pump(
      tester,
      HomePage(
        places: [
          ..._places,
          Place.fromJson({'id': 'unrated', 'name': 'Kedai Tanpa Rating'}),
          Place.fromJson({'id': 'unrated-2', 'name': 'Tempat Baca Baru'}),
        ],
        dataNote: '',
      ),
    );

    final cards = find.byType(FeaturedPlaceCard);
    expect(cards, findsNWidgets(2));
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    expect(first.size, second.size);
    expect(first.topRight.dx, lessThan(second.topLeft.dx));
    expect(first.top, second.top);
    final ratings = find.byType(PlaceRatingLabel);
    expect(
      tester.getTopLeft(ratings.at(0)).dy,
      tester.getTopLeft(ratings.at(1)).dy,
    );
    final reason = find.text(
      'Ruang baca dan koleksi referensi di tiga lantai kampus.',
    );
    final price = find.text('Rp20.000–Rp35.000');
    expect(reason, findsNothing);
    expect(price, findsNothing);
    expect(find.textContaining('ulasan', findRichText: true), findsWidgets);
    if (const bool.fromEnvironment('SELA_DEMO_RATINGS')) {
      final examples = find.textContaining(
        'ulasan (contoh)',
        findRichText: true,
      );
      expect(examples, findsNWidgets(2));
      final labels = tester.widgetList<RichText>(examples);
      expect(
        labels.map((label) => label.text.toPlainText()).toSet(),
        hasLength(2),
      );
    } else {
      expect(
        find.text('Rating belum tersedia', findRichText: true),
        findsNWidgets(2),
      );
    }
    expect(find.text('★ 4,7 · 163 ulasan', findRichText: true), findsOneWidget);
  });

  testWidgets('large text stacks recommended cards in one column', (
    tester,
  ) async {
    await _pump(tester, HomePage(places: _places, dataNote: ''), scale: 1.6);

    final cards = find.byType(FeaturedPlaceCard);
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    expect(first.left, second.left);
    expect(first.width, second.width);
    expect(first.bottom, lessThan(second.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the saved places count follows the visible bookmarks', (
    tester,
  ) async {
    final planner = await _pump(
      tester,
      SavedPlacesPage(examples: _places, dataNote: '', onBrowse: () {}),
    );

    expect(find.bySemanticsLabel('0 tempat tersimpan'), findsOneWidget);
    await planner.toggleSaved(_places.first.id);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('1 tempat tersimpan'), findsOneWidget);
    expect(find.widgetWithText(PlaceCard, _places.first.name), findsOneWidget);

    await planner.toggleSaved(_places.first.id);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('0 tempat tersimpan'), findsOneWidget);
    expect(find.text('Belum ada tempat tersimpan'), findsOneWidget);
  });
}
