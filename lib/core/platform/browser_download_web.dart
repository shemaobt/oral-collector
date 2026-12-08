import 'package:web/web.dart' as web;

void downloadFromUrl(String url) {
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = '';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
}
