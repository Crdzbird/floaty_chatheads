import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

Object? _roundTrip(Object? value) => FloatyChannels.codec.decodeMessage(
  FloatyChannels.codec.encodeMessage(value),
);

void main() {
  test('string-keyed maps decode as Map<String, dynamic>, nested too', () {
    final decoded = _roundTrip(<String, Object?>{
      'a': 1,
      'nested': <String, Object?>{'b': true},
      'list': <Object?>[
        <String, Object?>{'c': 'd'},
      ],
    });
    expect(decoded, isA<Map<String, dynamic>>());
    final map = decoded! as Map<String, dynamic>;
    expect(map['nested'], isA<Map<String, dynamic>>());
    expect((map['list'] as List).first, isA<Map<String, dynamic>>());
  });

  test('maps with other keys keep their keys', () {
    final decoded = _roundTrip(<Object?, Object?>{1: 'one', 'two': 2});
    expect(decoded, isNot(isA<Map<String, dynamic>>()));
    expect(decoded, <Object?, Object?>{1: 'one', 'two': 2});
  });

  test('whole-number doubles stay doubles', () {
    expect(_roundTrip(<String, Object?>{'x': 2.0})! as Map, {'x': 2.0});
    expect((_roundTrip(2.0)! as num).runtimeType, double);
  });
}
