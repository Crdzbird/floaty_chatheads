part of '../floaty_permission_gate.dart';

final class _FloatyPermissionGateState extends State<FloatyPermissionGate>
    with WidgetsBindingObserver {
  bool _granted = false;
  bool _loading = true;
  bool _checking = false;
  bool _deniedReported = false;
  Timer? _pollTimer;

  static const _pollInterval = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_checkPermission());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _granted) return;
    unawaited(_checkPermission());
  }

  Future<void> _checkPermission() async {
    if (_checking) return;
    _checking = true;
    final granted = await Floaty.checkPermission().whenComplete(
      () => _checking = false,
    );
    if (!mounted || _granted) return;
    setState(() {
      _granted = granted;
      _loading = false;
    });
    if (granted) {
      _pollTimer?.cancel();
      widget.onPermissionGranted?.call();
      return;
    }
    if (!_deniedReported) widget.onPermissionDenied?.call();
    _deniedReported = true;
    _startPolling();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer(_pollInterval, () => unawaited(_poll()));
  }

  Future<void> _poll() async {
    if (_granted || !mounted) return;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null && state != AppLifecycleState.resumed) return;
    await _checkPermission();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();
    return _granted ? widget.child : widget.fallback;
  }
}
