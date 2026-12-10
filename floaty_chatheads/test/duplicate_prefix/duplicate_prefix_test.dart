import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _toJson(int state) => {'value': state};

int _fromJson(Map<String, dynamic> json) => json['value'] as int? ?? 0;

FloatyStateChannel<int> _stateChannel() => FloatyStateChannel<int>(
  toJson: _toJson,
  fromJson: _fromJson,
  initialState: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(FloatyChannel.reset);

  final throwsStateError = throwsA(isA<StateError>());

  test('a second FloatyStateChannel throws in every build mode', () async {
    final first = _stateChannel();
    expect(_stateChannel, throwsStateError);
    expect(
      () => FloatyStateChannel<int>.overlay(
        toJson: _toJson,
        fromJson: _fromJson,
        initialState: 0,
      ),
      throwsStateError,
    );
    await first.dispose();
    await _stateChannel().dispose();
  });

  test(
    'a second FloatyActionRouter throws until the first is disposed',
    () async {
      final first = FloatyActionRouter();
      expect(FloatyActionRouter.new, throwsStateError);
      expect(FloatyActionRouter.overlay, throwsStateError);
      await first.dispose();
      await FloatyActionRouter().dispose();
    },
  );

  test('a FloatyProxyHost and a FloatyProxyClient share one prefix', () {
    final host = FloatyProxyHost();
    expect(FloatyProxyHost.new, throwsStateError);
    expect(FloatyProxyClient.new, throwsStateError);
    host.dispose();
    final client = FloatyProxyClient();
    expect(FloatyProxyHost.new, throwsStateError);
    expect(FloatyProxyClient.new, throwsStateError);
    client.dispose();
    FloatyProxyHost().dispose();
  });

  test('a standalone primitive next to a Kit throws', () async {
    final kit = FloatyHostKit<int>(
      stateToJson: _toJson,
      stateFromJson: _fromJson,
      initialState: 0,
    );
    expect(FloatyActionRouter.new, throwsStateError);
    expect(_stateChannel, throwsStateError);
    expect(FloatyProxyHost.new, throwsStateError);
    expect(
      () => FloatyHostKit<int>(
        stateToJson: _toJson,
        stateFromJson: _fromJson,
        initialState: 0,
      ),
      throwsStateError,
    );
    await kit.dispose();
  });

  test('the error names the classes that own a prefix', () {
    final first = FloatyProxyHost();
    addTearDown(first.dispose);
    expect(
      FloatyProxyHost.new,
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          contains('FloatyProxyHost'),
        ),
      ),
    );
  });
}
