import 'package:flutter_test/flutter_test.dart';

import 'package:scubalog/authenticator.dart';
import 'package:scubalog/models/dive.dart';

void main() {
  test('Dive.fromJson reads required and optional fields', () {
    final dive = Dive.fromJson({
      'id': 1,
      'location': 'Abrolhos, BA',
      'date': '2026-03-04',
      'maxDepthMeters': 18,
      'bottomTimeMinutes': 42,
      'waterTempCelsius': 25.5,
    }, ownerId: 7);

    expect(dive.maxDepthMeters, 18.0);
    expect(dive.waterTempCelsius, 25.5);
    expect(dive.buddy, isNull);
    expect(dive.image, 'default_dive.jpg');
    expect(dive.ownerId, 7);
    expect(dive.formattedDate, '04/03/2026');
  });

  test('formatNumber hides ".0" and uses a decimal comma', () {
    expect(formatNumber(18.0), '18');
    expect(formatNumber(28.5), '28,5');
  });

  test('Authenticator accepts only the right credentials', () async {
    final user = await Authenticator.login('ana@scubalog.com', '123456');
    expect(user?.name, 'Ana Costa');

    expect(await Authenticator.login('ana@scubalog.com', 'wrong'), isNull);
  });
}
