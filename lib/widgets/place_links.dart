import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

Future<void> openPlaceLink(BuildContext context, String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) return;
  const channel = MethodChannel('sela/links');
  try {
    if (await channel.invokeMethod<bool>('openHttps', uri.toString()) == true) {
      return;
    }
  } on MissingPluginException {
    // Other targets use the clipboard fallback.
  } on PlatformException {
    // Let the user copy the address when the browser cannot be opened.
  }
  await Clipboard.setData(ClipboardData(text: url));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Tautan disalin. Buka lewat browser.')),
  );
}
