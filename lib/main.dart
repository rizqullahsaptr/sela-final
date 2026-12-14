import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/place_repository.dart';

void main() {
  const baseUrl = String.fromEnvironment(
    'SELA_API_BASE_URL',
    defaultValue: kDebugMode ? 'http://10.0.2.2:8733' : '',
  );
  runApp(
    const SelaApp(
      repository: PlaceRepository(apiBaseUrl: baseUrl == '' ? null : baseUrl),
    ),
  );
}
