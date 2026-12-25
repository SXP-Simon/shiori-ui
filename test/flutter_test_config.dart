import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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

Future<void> _loadFamily(
  Directory root,
  String family,
  List<String> files,
) async {
  final List<ByteData> buffers = <ByteData>[];
  for (final String fileName in files) {
    final File file = File('${root.path}/assets/fonts/$fileName');
    final Uint8List bytes = await file.readAsBytes();
    buffers.add(ByteData.sublistView(bytes));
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
  await _loadFamily(root, 'PlayfairDisplay', <String>[
    'PlayfairDisplay-Variable.ttf',
    'PlayfairDisplay-Italic-Variable.ttf',
  ]);
  await _loadFamily(root, 'LXGWWenKai', <String>[
    'LXGWWenKaiLite-Regular.ttf',
    'LXGWWenKaiLite-Medium.ttf',
  ]);

  await testMain();
}
