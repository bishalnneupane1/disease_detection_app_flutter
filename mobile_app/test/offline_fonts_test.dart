import 'package:crop_disease_detector/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  testWidgets('every font weight is bundled, so none is downloaded',
      (tester) async {
    configureFonts();
    expect(GoogleFonts.config.allowRuntimeFetching, isFalse);
    final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
        .listAssets()
        .where((path) => path.endsWith('.ttf'));
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      expect(assets, contains('assets/fonts/Poppins-$weight.ttf'));
    }
  });
}
