import 'package:flutter/services.dart';

/// [StandardMessageCodec] that decodes maps with only `String` keys as
/// `Map<String, dynamic>`, the type `JSONMessageCodec` produced before
/// 3.1.0, so `data is Map<String, dynamic>` checks keep working. Maps with
/// other keys decode as `Map<Object?, Object?>`.
final class FloatyMessageCodec extends StandardMessageCodec {
  /// Creates the codec.
  const factory FloatyMessageCodec() = FloatyMessageCodec._;

  const FloatyMessageCodec._();

  static const int _mapType = 13;

  @override
  Object? readValueOfType(int type, ReadBuffer buffer) {
    if (type != _mapType) return super.readValueOfType(type, buffer);
    final length = readSize(buffer);
    final keys = List<Object?>.generate(length, (_) => null);
    final values = List<Object?>.generate(length, (_) => null);
    for (var i = 0; i < length; i++) {
      keys[i] = readValue(buffer);
      values[i] = readValue(buffer);
    }
    if (keys.every((key) => key is String)) {
      return <String, dynamic>{
        for (var i = 0; i < length; i++) keys[i]! as String: values[i],
      };
    }
    return <Object?, Object?>{
      for (var i = 0; i < length; i++) keys[i]: values[i],
    };
  }
}
