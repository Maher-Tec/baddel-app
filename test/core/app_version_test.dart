import 'dart:convert';
import 'dart:io';

import 'package:badeli/core/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the shown version matches pubspec.yaml and version.json', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(
      r'^version:\s*([\d.]+)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1);
    final manifest =
        jsonDecode(File('version.json').readAsStringSync())
            as Map<String, dynamic>;

    expect(appVersion, version);
    expect(manifest['version'], version);
  });
}
