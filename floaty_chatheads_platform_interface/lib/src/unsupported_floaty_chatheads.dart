import 'package:floaty_chatheads_platform_interface/floaty_chatheads_platform_interface.dart';

/// The default [FloatyChatheadsPlatform] used when no platform package has
/// registered itself, for example on web or desktop.
///
/// Every call throws, because floaty_chatheads only runs on Android and iOS.
final class UnsupportedFloatyChatheads extends FloatyChatheadsPlatform {}
