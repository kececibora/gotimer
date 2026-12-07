import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gotimer/main.dart';

void main() {
  test('Ana ekrandaki sürüm pubspec.yaml ile aynı', () {
    // Eskiden ekranda elle yazılmış "v.2.2.0" vardı, uygulama 2.2.1'di.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\d+\.\d+\.\d+)\+\d+',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(kAppVersion, match!.group(1));
  });
}
