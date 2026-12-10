import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the default instance throws until a platform registers', () {
    final platform = FloatyChatheadsPlatform.instance;
    expect(platform.checkPermission, throwsUnimplementedError);
    expect(platform.isActive, throwsUnimplementedError);
  });
}
