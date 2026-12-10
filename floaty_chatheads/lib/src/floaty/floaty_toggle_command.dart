import 'package:floaty_chatheads/src/floaty/floaty_show_command.dart';
import 'package:floaty_chatheads/src/floaty_options.dart';
import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// Implementation of `Floaty.toggleWith`.
final class FloatyToggleCommand {
  FloatyToggleCommand._();

  /// Closes the chathead when it is visible, otherwise shows it with
  /// [options].
  static Future<bool> toggleWith([
    FloatyOptions options = const FloatyOptions(),
  ]) async {
    if (await _closeIfActive()) return false;
    return await FloatyShowCommand.showWith(options);
  }

  static Future<bool> _closeIfActive() async {
    if (!await FloatyChatheadsPlatform.instance.isActive()) return false;
    await FloatyShowCommand.close();
    return true;
  }
}
