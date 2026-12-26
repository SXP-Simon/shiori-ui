import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('WenKai registers each physical font once', () async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final family = manifest.singleWhere(
      (entry) => entry['family'] == 'LXGWWenKai',
    );
    final faces = family['fonts'] as List;
    expect(faces.map((face) => face['weight']), [400, 500]);
    expect(faces.map((face) => face['asset']).toSet(), {
      'assets/fonts/LXGWWenKaiLite-Regular.ttf',
      'assets/fonts/LXGWWenKaiLite-Medium.ttf',
    });
  });
}
