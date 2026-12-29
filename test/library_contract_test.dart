import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

Iterable<File> _dartFiles(String path) => Directory(path)
    .listSync(recursive: true, followLinks: false)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

// A source guard, independent of an IDE or the host checkout. Check literal
// URIs, including the alternatives in conditional imports and exports.
Iterable<String> _imports(File file) sync* {
  final directives = RegExp(
    r'''^\s*(?:import|export|part)\s+([^;]+);''',
    multiLine: true,
  );
  final strings = RegExp('''["']([^"']+)["']''');
  for (final directive in directives.allMatches(file.readAsStringSync())) {
    for (final uri in strings.allMatches(directive[1]!)) {
      yield uri[1]!;
    }
  }
}

void main() {
  test('the UI library has one public entry and a Flutter-only runtime', () {
    final manifest = loadYaml(File('pubspec.yaml').readAsStringSync());
    expect(
      manifest['dependencies'],
      equals({
        'flutter': {'sdk': 'flutter'},
      }),
    );
    expect(
      Directory('lib')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => f.uri.pathSegments.last),
      ['shiori_ui.dart'],
    );
    final root = Directory('lib').absolute.uri;
    for (final file in _dartFiles('lib')) {
      for (final uri in _imports(file)) {
        final local = file.absolute.uri.resolve(uri);
        expect(
          uri.startsWith('package:flutter/') ||
              uri.startsWith('package:shiori_ui/') ||
              (uri.startsWith('dart:') && uri != 'dart:io') ||
              local.toString().startsWith(root.toString()),
          isTrue,
          reason:
              '${file.path} imports host, platform I/O or another package via $uri',
        );
      }
    }
  });

  test('the example and tests are consumers of the public API', () {
    for (final path in ['example/lib', 'test', 'example/test']) {
      final lib = Directory('lib').absolute.uri.toString();
      for (final file in _dartFiles(path)) {
        for (final uri in _imports(file)) {
          if (uri.startsWith('package:shiori_ui/')) {
            expect(uri, 'package:shiori_ui/shiori_ui.dart', reason: file.path);
          } else {
            expect(
              file.absolute.uri.resolve(uri).toString(),
              isNot(startsWith(lib)),
              reason: file.path,
            );
          }
        }
      }
    }
  });
}
