part of '../mini_player_overlay.dart';

final class _MiniPlayerOverlayState extends State<MiniPlayerOverlay> {
  String _title = 'No track';
  String _artist = '';
  bool _isPlaying = false;
  late final StreamSubscription<Object?> _dataSub;
  late final StreamSubscription<String> _tapSub;

  @override
  void initState() {
    super.initState();
    FloatyOverlay.setUp();
    _dataSub = FloatyOverlay.onData.listen((data) {
      if (data is! Map || !mounted) return;
      setState(() {
        if (data['title'] != null) _title = '${data['title']}';
        if (data['artist'] != null) _artist = '${data['artist']}';
        if (data['isPlaying'] is bool) _isPlaying = data['isPlaying'] as bool;
      });
    });
    _tapSub = FloatyOverlay.onTapped.listen((_) => _sendAction('toggle'));
    unawaited(FloatyOverlay.shareData({'action': 'requestState'}));
  }

  void _sendAction(String action) {
    unawaited(FloatyOverlay.shareData({'action': action}));
  }

  @override
  Widget build(BuildContext context) => FloatyMiniPlayer(
    title: _title,
    subtitle: _artist.isEmpty ? null : _artist,
    isPlaying: _isPlaying,
    onPlayPause: () => _sendAction('toggle'),
    onNext: () => _sendAction('next'),
    onPrevious: () => _sendAction('prev'),
    onClose: () => unawaited(FloatyOverlay.closeOverlay()),
  );

  @override
  void dispose() {
    unawaited(_dataSub.cancel());
    unawaited(_tapSub.cancel());
    FloatyOverlay.dispose();
    super.dispose();
  }
}
