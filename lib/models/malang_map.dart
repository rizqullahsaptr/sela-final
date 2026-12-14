import 'dart:math' as math;
import 'dart:ui';

const malangMapAsset = 'assets/images/malang_basemap.webp';
const malangMapSize = Size(1440, 1084);
const malangMapCredit =
    '© OpenStreetMap contributors · OpenFreeMap · OpenMapTiles';

/// Fractional position on the bundled Web Mercator image.
Offset? malangMapPosition(({double latitude, double longitude})? coordinates) {
  const west = 112.527;
  const east = 112.735;
  const north = -7.900;
  const south = -8.055;
  if (coordinates == null ||
      !(coordinates.longitude >= west &&
          coordinates.longitude <= east &&
          coordinates.latitude >= south &&
          coordinates.latitude <= north)) {
    return null;
  }

  double mercatorY(double latitude) =>
      math.log(math.tan(math.pi / 4 + latitude * math.pi / 360));
  final top = mercatorY(north);
  return Offset(
    (coordinates.longitude - west) / (east - west),
    (top - mercatorY(coordinates.latitude)) / (top - mercatorY(south)),
  );
}
