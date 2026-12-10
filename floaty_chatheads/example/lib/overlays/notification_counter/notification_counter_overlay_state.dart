part of '../notification_counter_overlay.dart';

final class _NotificationCounterOverlayState
    extends State<NotificationCounterOverlay> {
  int _count = 0;
  StreamSubscription<Object?>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = FloatyOverlay.onData.listen((data) {
      if (!mounted) return;
      setState(() {
        if (data is Map && data['count'] is int) _count = data['count'] as int;
      });
    });
    unawaited(FloatyOverlay.shareData({'action': 'requestState'}));
  }

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    FloatyOverlay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FloatyNotificationCard(
    title: _count == 1 ? '1 notification' : '$_count notifications',
    body: _count == 0 ? 'You are all caught up.' : 'Sent from the main app.',
    icon: Icons.notifications,
    accentColor: _count == 0 ? Colors.grey : Colors.red,
    onDismiss: () => unawaited(FloatyOverlay.closeOverlay()),
    actions: [
      if (_count > 0)
        FloatyNotificationAction(
          label: 'Clear',
          onPressed: () =>
              unawaited(FloatyOverlay.shareData({'action': 'clear'})),
        ),
    ],
  );
}
