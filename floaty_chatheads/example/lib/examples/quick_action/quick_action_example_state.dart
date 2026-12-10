part of '../quick_action_example.dart';

final class _QuickActionExampleState extends State<QuickActionExample> {
  List<QuickActionLogEntry> _log = const [];
  StreamSubscription<Object?>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = Floaty.onData.listen((raw) {
      if (!mounted) return;
      setState(() => _log = _append(_log, raw));
    });
  }

  static List<QuickActionLogEntry> _append(
    List<QuickActionLogEntry> log,
    Object? raw,
  ) {
    if (raw is! Map) return log;
    final action = raw['action'];
    if (action is! String) return log;
    return [
      QuickActionLogEntry(action: action, time: DateTime.now()),
      ...log,
    ].take(100).toList();
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => QuickActionPage(log: _log);
}
