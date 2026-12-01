import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _fontLicenseAssets = {
  'Geist': 'assets/fonts/OFL-Geist.txt',
  'Caveat Brush': 'assets/fonts/OFL-CaveatBrush.txt',
  'Noto Sans': 'assets/fonts/OFL-NotoSans.txt',
};

void registerFontLicenses() {
  _fontLicenseAssets.forEach((family, asset) {
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks([
        family,
      ], await rootBundle.loadString(asset));
    });
  });
}
