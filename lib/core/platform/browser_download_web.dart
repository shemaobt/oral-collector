import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

void saveInBrowser(Uint8List bytes, String filename) {
  final url = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS));
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = filename;
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
}
