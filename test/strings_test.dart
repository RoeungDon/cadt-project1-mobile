import 'package:flutter_test/flutter_test.dart';
import 'package:cadt_project1_mobile/app/utils/strings.dart';

void main() {
  test('Khmer and English have the same keys', () {
    final km = kStrings['km']!.keys.toSet();
    final en = kStrings['en']!.keys.toSet();
    expect(km.difference(en), isEmpty);
    expect(en.difference(km), isEmpty);
  });

  test('the demo label is in both languages', () {
    expect(kStrings['km']!['login.demo'], isNotEmpty);
    expect(kStrings['en']!['login.demo'], contains('demo'));
  });
}
