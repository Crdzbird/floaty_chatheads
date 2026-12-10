part of '../quick_action_overlay.dart';

final class _QuickActionOverlayState extends State<QuickActionOverlay> {
  bool _expanded = true;
  StreamSubscription<String>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = FloatyOverlay.onTapped.listen((_) {
      if (!mounted) return;
      final next = !_expanded;
      unawaited(
        next
            ? FloatyOverlay.resizeContent(200, 300)
            : FloatyOverlay.resizeContent(60, 60),
      );
      setState(() => _expanded = next);
    });
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    FloatyOverlay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _expanded ? const QuickActionStrip() : const SizedBox.shrink();
}
