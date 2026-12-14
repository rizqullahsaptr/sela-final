import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sela/models/place.dart';
import 'package:sela/pages/place_map_page.dart';

void main() {
  testWidgets('peta mencakup Buring dan kembali fokus saat pin berubah', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 950);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final south = Place.fromJson({
      'id': 'buring',
      'name': 'Coworking Buring Uji',
      'area': 'Buring',
      'latitude': -8.021,
      'longitude': 112.657,
    });
    final north = Place.fromJson({
      'id': 'tlogomas',
      'name': 'Perpustakaan Tlogomas Uji',
      'area': 'Tlogomas',
      'latitude': -7.927,
      'longitude': 112.598,
    });
    final missing = Place.fromJson({'id': 'missing'});

    Future<void> showMap(List<Place> places) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PlaceMapPage(
              places: places,
              selectedArea: '',
              onAreaSelected: (_) {},
              filters: const SizedBox.shrink(),
              onOpenPlace: (_) {},
              onBrowse: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    final southPin = find.byTooltip('Pilih ${south.name}');
    final northPin = find.byTooltip('Pilih ${north.name}');
    final map = find.byType(InteractiveViewer);

    await showMap([south, north, missing]);
    expect(find.text('2 lokasi di peta'), findsOneWidget);
    expect(find.byKey(const ValueKey('map-result-missing')), findsNothing);
    expect(
      find.text('1 tempat di katalog belum punya titik peta.'),
      findsOneWidget,
    );
    expect(southPin.hitTestable(), findsOneWidget);
    expect(northPin.hitTestable(), findsOneWidget);

    await showMap([south]);
    expect(find.text('1 lokasi di peta'), findsOneWidget);
    expect(northPin, findsNothing);
    expect(southPin.hitTestable(), findsOneWidget);
    expect(
      (tester.getCenter(southPin) - tester.getCenter(map)).distance,
      lessThan(26),
    );
    final focusedSouth = tester.getCenter(southPin);
    final drag = await tester.startGesture(focusedSouth);
    await drag.moveBy(const Offset(-45, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.moveBy(const Offset(-60, 0));
    await tester.pump(const Duration(milliseconds: 100));
    await drag.up();
    await tester.pumpAndSettle();
    expect(tester.getCenter(southPin).dx, lessThan(focusedSouth.dx - 30));

    await showMap([north]);
    expect(southPin, findsNothing);
    expect(northPin.hitTestable(), findsOneWidget);
    expect(
      (tester.getCenter(northPin) - tester.getCenter(map)).distance,
      lessThan(50),
    );

    await showMap([missing]);
    expect(find.text('0 lokasi di peta'), findsOneWidget);
  });

  testWidgets('pin yang berdekatan tetap dapat dipilih satu per satu', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 950);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final places = [
      for (var i = 0; i < 2; i++)
        Place.fromJson({
          'id': 'uji-$i',
          'name': 'Tempat uji $i',
          'area': 'Tlogomas',
          'latitude': -7.925,
          'longitude': 112.60 + i * 0.0001,
        }),
    ];
    Place? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PlaceMapPage(
            places: places,
            selectedArea: '',
            onAreaSelected: (_) {},
            filters: const SizedBox.shrink(),
            onOpenPlace: (place) => opened = place,
            onBrowse: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final group = find.byTooltip('Pilih dari 2 lokasi');
    expect(group.hitTestable(), findsOneWidget);
    expect(find.text('2 lokasi di peta'), findsOneWidget);
    await tester.tap(group);
    await tester.pumpAndSettle();
    expect(find.text('Pilih tempat'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.widgetWithText(ListTile, places.last.name),
      ),
    );
    await tester.pumpAndSettle();
    final result = find.byKey(ValueKey('map-result-${places.last.id}'));
    await tester.ensureVisible(result);
    expect(tester.widget<ListTile>(result).selected, isTrue);
    await tester.tap(result);
    expect(opened, places.last);
  });
}
