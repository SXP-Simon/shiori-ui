import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Resolves the repository root containing `assets/fonts/` regardless of
/// whether `flutter test` is invoked from the package root or a subdirectory.
Directory _resolvePackageRoot() {
  Directory current = Directory.current.absolute;
  while (true) {
    final File pubspec = File('${current.path}/pubspec.yaml');
    final Directory fontsDir = Directory('${current.path}/assets/fonts');
    if (pubspec.existsSync() && fontsDir.existsSync()) {
      return current;
    }
    final Directory parent = current.parent;
    if (parent.path == current.path) {
      return Directory.current.absolute;
    }
    current = parent;
  }
}

Future<ByteData> _readFontBytes(Directory root, String fileName) async {
  final File file = File('${root.path}/assets/fonts/$fileName');
  final Uint8List bytes = await file.readAsBytes();
  return ByteData.sublistView(bytes);
}

Future<void> _loadFamily(
  Directory root,
  String family,
  List<String> files,
) async {
  final List<ByteData> buffers = <ByteData>[];
  for (final String fileName in files) {
    buffers.add(await _readFontBytes(root, fileName));
  }

  for (final String key in <String>[family, 'packages/shiori_ui/$family']) {
    final FontLoader loader = FontLoader(key);
    for (final ByteData buffer in buffers) {
      loader.addFont(Future<ByteData>.value(buffer));
    }
    await loader.load();
  }
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  final Directory root = _resolvePackageRoot();
  await _loadFamily(root, 'Playfair Display', <String>[
    'PlayfairDisplay-Regular.ttf',
    'PlayfairDisplay-Italic.ttf',
  ]);
  await _loadFamily(root, 'Cormorant Garamond', <String>[
    'CormorantGaramond-Regular.ttf',
    'CormorantGaramond-Italic.ttf',
  ]);
  await _loadFamily(root, 'LXGW Neo ZhiSong', <String>[
    'LXGWNeoZhiSong.ttf',
  ]);
  await _loadFamily(root, 'Zhuque Fangsong', <String>[
    'ZhuqueFangsong-Regular.ttf',
  ]);

  await testMain();
}
