import 'package:flutter_test/flutter_test.dart';
import 'package:mornye/models/settings.dart';

void main() {
  test('the setting defaults to on and round-trips through JSON', () {
    expect(const AppSettings().autoUpdateExtensions, isTrue);
    expect(AppSettings.fromJson(const {}).autoUpdateExtensions, isTrue);
    final off = const AppSettings().copyWith(autoUpdateExtensions: false);
    expect(off.toJson()['autoUpdateExtensions'], isFalse);
    expect(AppSettings.fromJson(off.toJson()).autoUpdateExtensions, isFalse);
  });
}
