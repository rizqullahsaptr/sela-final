import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

typedef PlacePhotoAuthor = ({String name, String url, String avatar});
typedef PlacePhoto = ({
  String id,
  String imageUrl,
  String sourceUrl,
  List<PlacePhotoAuthor> authors,
  String credit,
  String licenseUrl,
});
typedef PlacePhotoResult = ({String status, PlacePhoto? photo});

class PlacePhotoRepository {
  const PlacePhotoRepository(this.baseUrl, {this.client});

  final String? baseUrl;
  final http.Client? client;

  Future<PlacePhotoResult> search(String name, String area) =>
      _load({'name': name, 'area': area});

  Future<PlacePhoto?> byId(String id) async => (await _load({'id': id})).photo;

  Future<PlacePhotoResult> _load(Map<String, String> query) async {
    final base = Uri.tryParse(baseUrl ?? '');
    if (base == null || !base.hasAuthority) {
      return (status: 'unconfigured', photo: null);
    }
    final transport = client ?? http.Client();
    try {
      final url = base.replace(
        pathSegments: [
          ...base.pathSegments.where((segment) => segment.isNotEmpty),
          'place-photo',
        ],
        queryParameters: query,
      );
      final response = await transport
          .get(url)
          .timeout(const Duration(seconds: 14));
      if (response.statusCode != 200) {
        return (status: 'unavailable', photo: null);
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        return (status: 'unavailable', photo: null);
      }
      if (data['status'] case 'missing' || 'unconfigured') {
        return (status: data['status'] as String, photo: null);
      }
      final id = data['id'];
      final imageUrl = _httpsUrl(data['imageUrl']);
      final sourceUrl = _httpsUrl(data['sourceUrl']);
      if (data['status'] != 'found' ||
          id is! String ||
          id.isEmpty ||
          imageUrl.isEmpty ||
          sourceUrl.isEmpty) {
        return (status: 'unavailable', photo: null);
      }
      final authors = data['authors'];
      return (
        status: 'found',
        photo: (
          id: id,
          imageUrl: imageUrl,
          sourceUrl: sourceUrl,
          credit: data['credit'] is String ? data['credit'] as String : '',
          licenseUrl: _httpsUrl(data['licenseUrl']),
          authors: [
            if (authors is List)
              for (final author in authors.whereType<Map<String, dynamic>>())
                if (author['displayName'] case final String name)
                  (
                    name: name,
                    url: _httpsUrl(author['uri']),
                    avatar: _httpsUrl(author['photoUri']),
                  ),
          ],
        ),
      );
    } on TimeoutException {
      return (status: 'unavailable', photo: null);
    } on http.ClientException {
      return (status: 'unavailable', photo: null);
    } on FormatException {
      return (status: 'unavailable', photo: null);
    } finally {
      if (client == null) transport.close();
    }
  }

  static String _httpsUrl(Object? value) {
    if (value is! String) return '';
    final uri = Uri.tryParse(value.startsWith('//') ? 'https:$value' : value);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return '';
    }
    return uri.toString();
  }
}
