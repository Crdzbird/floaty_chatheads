import 'package:floaty_chatheads/advanced.dart';
import 'package:floaty_chatheads/floaty_chatheads.dart';
import 'package:floaty_chatheads/src/floaty_channel.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _toJson(int state) => {'value': state};

int _fromJson(Map<String, dynamic> json) => json['value'] as int? ?? 0;

FloatyHostKit<int> _hostKit() => FloatyHostKit<int>(
  stateToJson: _toJson,
  stateFromJson: _fromJson,
  initialState: 0,
);

FloatyOverlayKit<int> _overlayKit() => FloatyOverlayKit<int>(
  stateToJson: _toJson,
  stateFromJson: _fromJson,
  initialState: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(FloatyChannel.reset);

  final throwsStateError = throwsA(isA<StateError>());

  test('a host kit that fails on its state part keeps nothing', () async {
    final taken = FloatyStateChannel<int>(
      toJson: _toJson,
      fromJson: _fromJson,
      initialState: 0,
    );
    expect(_hostKit, throwsStateError);
    await FloatyActionRouter().dispose();
    await taken.dispose();
    await _hostKit().dispose();
  });

  test('a host kit that fails on its proxy part keeps nothing', () async {
    final taken = FloatyProxyHost();
    expect(_hostKit, throwsStateError);
    await FloatyActionRouter().dispose();
    await FloatyStateChannel<int>(
      toJson: _toJson,
      fromJson: _fromJson,
      initialState: 0,
    ).dispose();
    taken.dispose();
    await _hostKit().dispose();
  });

  test('an overlay kit that fails on its proxy part keeps nothing', () async {
    final taken = FloatyProxyHost();
    expect(_overlayKit, throwsStateError);
    await FloatyActionRouter.overlay().dispose();
    taken.dispose();
    await _overlayKit().dispose();
  });
}
