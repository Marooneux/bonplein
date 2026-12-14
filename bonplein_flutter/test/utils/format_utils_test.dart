import 'package:bonplein_flutter/utils/format_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('les prix sont écrits avec une virgule', () {
    expect(formaterNombre(2.25, 3), '2,250');
    expect(formaterNombre(1.8, 1), '1,8');
  });
}
