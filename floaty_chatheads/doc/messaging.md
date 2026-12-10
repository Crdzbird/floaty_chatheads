# Messaging between the app and the overlay

The main app and the overlay run in separate Flutter engines. They share
no memory, so everything goes through messages. There is one path, in
three layers:

| Layer | Main app | Overlay | Use it for |
|---|---|---|---|
| Raw data | `Floaty.send`, `Floaty.onData` | `FloatyOverlay.shareData`, `FloatyOverlay.onData` | Simple messages, prototypes |
| Kits | `FloatyHostKit` | `FloatyOverlayKit` or `FloatyOverlayScope` | Typed actions, shared state, RPC |
| Proxy streams | `FloatyProxyStream(key)` | `FloatyProxyStream.overlay(key)` | High-frequency one-way data |

All three share one native channel, and each layer uses its own prefix,
so they can be used together.

Back to the [package README](../README.md).

## Raw data

```dart
Future<void> appSide() async {
  Floaty.onData.listen((data) => debugPrint('Overlay said: $data'));
  await Floaty.send({'message': 'Hello overlay!'});
}

Future<void> overlaySide() async {
  FloatyOverlay.onData.listen((data) => debugPrint('App said: $data'));
  await FloatyOverlay.shareData({'action': 'button_pressed'});
}
```

- Messages use `StandardMessageCodec` and are forwarded natively as raw
  bytes. Doubles stay doubles, `Uint8List` can be sent directly, and
  maps with `String` keys arrive as `Map<String, dynamic>`.
- Messages that arrive before anything listens to `onData` are kept and
  delivered to the first listener.
- `Floaty.showWith` returns once the overlay listens, so a `send` right
  after it is delivered.
- `Floaty.send` completes even if the overlay closes while it handles
  the message.

## The Kits

A Kit bundles a typed action router, a state channel and a request and
response service layer behind one object and one `dispose`. Use
`FloatyHostKit` in the main app and `FloatyOverlayKit` (or the
`FloatyOverlayScope` widget) in the overlay.

### Actions

An action is a class with a `static const` `ActionKey`, so the routing
string and `fromJson` live with the type:

```dart
class IncrementAction extends FloatyAction {
  const IncrementAction({required this.amount});

  factory IncrementAction.fromJson(Map<String, dynamic> json) =>
      IncrementAction(amount: json['amount'] as int);

  static const key = ActionKey<IncrementAction>(
    'increment',
    IncrementAction.fromJson,
  );

  final int amount;

  @override
  String get type => key.type;

  @override
  Map<String, dynamic> toJson() => {'amount': amount};
}
```

### State

The shared state is any class with `toJson` and `fromJson`:

```dart
class CounterState {
  const CounterState({this.counter = 0});

  factory CounterState.fromJson(Map<String, dynamic> json) =>
      CounterState(counter: json['counter'] as int? ?? 0);

  final int counter;

  Map<String, dynamic> toJson() => {'counter': counter};
}
```

### Main app: FloatyHostKit

```dart
final hostKit = FloatyHostKit<CounterState>(
  stateToJson: (s) => s.toJson(),
  stateFromJson: CounterState.fromJson,
  initialState: const CounterState(),
);

Future<void> startHost() async {
  hostKit
    ..onAction(IncrementAction.key, (action) async {
      await hostKit.setState(
        CounterState(counter: hostKit.state.counter + action.amount),
      );
    })
    ..registerService(
      'time',
      (method, params) => {'iso': DateTime.now().toIso8601String()},
    );
  hostKit.onStateChanged.listen((s) => debugPrint('Counter ${s.counter}'));
  await hostKit.setState(const CounterState(counter: 42));
}
```

### Overlay: FloatyOverlayKit

```dart
final overlayKit = FloatyOverlayKit<CounterState>(
  stateToJson: (s) => s.toJson(),
  stateFromJson: CounterState.fromJson,
  initialState: const CounterState(),
);

Future<void> useOverlayKit() async {
  await overlayKit.dispatch(const IncrementAction(amount: 1));
  final time = await overlayKit.callService(
    'time',
    'now',
    fallback: () => {'iso': 'offline'},
  );
  debugPrint('Main app time: $time');
}
```

### FloatyOverlayScope

In the overlay, `FloatyOverlayScope` owns a `FloatyOverlayKit`, rebuilds
on every state or connection change, and disposes everything on
unmount. Descendants reach the kit with `FloatyOverlayScope.of<S>`:

```dart
@pragma('vm:entry-point')
void counterOverlay() => FloatyOverlayApp.run(
  FloatyOverlayScope<CounterState>(
    stateToJson: (s) => s.toJson(),
    stateFromJson: CounterState.fromJson,
    initialState: const CounterState(),
    builder: (context, kit, state, connected) => TextButton(
      onPressed: () => kit.dispatch(const IncrementAction(amount: 1)),
      child: Text(connected ? 'Count: ${state.counter}' : 'Offline'),
    ),
  ),
  bubble: const FloatyBubble(label: 'Counter'),
);
```

### Kit members

| Member | Host | Overlay | Description |
|---|---|---|---|
| `onAction(key, handler)` / `offAction(key)` | Yes | Yes | Registers or removes the handler for an action type. |
| `dispatch(action)` | Yes | Yes | Sends an action. The overlay queues it while the main app is away. |
| `queueLength` | Yes | Yes | Queued actions; always 0 on the host. |
| `state`, `onStateChanged` | Yes | Yes | Current state and incoming changes from the other side. |
| `setState(state)` | Yes | Yes | Replaces the state and syncs it. |
| `updateState(map)` | Yes | Yes | Shallow-merges top-level keys and syncs; nested objects are replaced. |
| `registerService(name, handler)` / `unregisterService(name)` | Yes | No | Exposes a service the overlay can call. The handler gets `(method, params)`. |
| `callService(name, method, params:, fallback:)` | No | Yes | Calls a host service. Returns `fallback()` when the app is disconnected, or throws `FloatyProxyDisconnectedException` without one. |
| `isConnected`, `onConnectionChanged` | No | Yes | Whether the main app is connected. |
| `dispose()` | Yes | Yes | Disposes the router, state channel and proxy. |

Both constructors take `maxQueueSize` (default 100) and
`overflowStrategy` (`QueueOverflowStrategy.dropOldest` by default); the
overlay kit also takes `proxyTimeout` (10 seconds).

Keep one kit per side. Standalone routers, state channels or proxies
created next to a kit register on the same channel prefixes and would
collide.

## Proxy streams

For data that changes many times a second (GPS, sensors, playback
progress), `FloatyProxyStream` pushes typed values from the main app to
the overlay. Define a `StreamKey` once and use it on both sides:

```dart
class GpsCoord {
  const GpsCoord(this.lat, this.lng);

  factory GpsCoord.fromJson(Map<String, dynamic> json) =>
      GpsCoord(json['lat'] as double, json['lng'] as double);

  final double lat;
  final double lng;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};
}

final gpsKey = StreamKey<GpsCoord>(
  name: 'gps',
  toJson: (c) => c.toJson(),
  fromJson: GpsCoord.fromJson,
);

Future<void> produceGps() async {
  final gps = FloatyProxyStream(gpsKey);
  await gps.add(const GpsCoord(12.13, -86.25));
}

void consumeGps() {
  final gps = FloatyProxyStream.overlay(gpsKey);
  gps.stream.listen((c) => debugPrint('At ${c.lat}, ${c.lng}'));
}
```

Several streams with different keys can run at once. `latest` holds the
last value, and `dispose()` releases the stream.

## Connection state

On Android the overlay can outlive the main app (see
[overlay survival](android.md#overlay-survival)). `FloatyConnectionState`
tells the overlay whether the main app is there:

```dart
void watchConnection() {
  debugPrint('Connected: ${FloatyConnectionState.isMainAppConnected}');
  FloatyConnectionState.onConnectionChanged.listen(
    (connected) => debugPrint(connected ? 'Back online' : 'Offline'),
  );
}
```

`FloatyOverlay.setUp` sets it up. `FloatyOverlayKit.isConnected`,
`FloatyOverlayScope` and `FloatyScopeData.isMainAppConnected` expose the
same value. While disconnected, overlay actions are queued and flushed
in order on reconnection, and service calls return their fallback.

## The primitives in advanced.dart

The Kits are built from four primitives. Import
`package:floaty_chatheads/advanced.dart` only when you need one on its
own, for example a router without state syncing. Keep a single instance
of each per isolate, and do not mix them with a Kit.

```dart
Future<void> routerOnly() async {
  final router = FloatyActionRouter()
    ..on(IncrementAction.key, (a) => debugPrint('+${a.amount}'));
  final overlayRouter = FloatyActionRouter.overlay(maxQueueSize: 50);
  await overlayRouter.dispatch(const IncrementAction(amount: 5));
  await router.dispose();
  await overlayRouter.dispose();
}
```

| Primitive | Main app | Overlay | Description |
|---|---|---|---|
| `FloatyActionRouter` | `FloatyActionRouter()` | `FloatyActionRouter.overlay()` | `on`, `off`, `dispatch`, `queueLength`, `dispose`. The overlay side queues while disconnected. |
| `FloatyStateChannel<S>` | `FloatyStateChannel(...)` | `FloatyStateChannel.overlay(...)` | `state`, `onStateChanged`, `setState`, `updateState`, `dispose`. |
| `FloatyProxyHost` | `FloatyProxyHost()` | | `register(service, handler)`, `unregister`, `dispose`. |
| `FloatyProxyClient` | | `FloatyProxyClient(timeout: ...)` | `call(service, method, params:, fallback:)`, `dispose`. |

Proxy calls fail with `FloatyProxyTimeoutException`,
`FloatyProxyDisconnectedException` or `FloatyProxyErrorException` (when
the host handler throws), all subclasses of `FloatyProxyException`.

## Replacing the deprecated helpers

`FloatyMessenger`, `FloatyDataBuilder` and `FloatyOverlayBuilder` are
deprecated and removed in 4.0.0. Use raw `send` and `onData` for simple
data, or a Kit for typed messages and state. Before and after code is in
the [migration guide](migration.md#330-moving-to-floatyoptions).
