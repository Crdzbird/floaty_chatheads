# floaty_chatheads example

A gallery of 20 runnable demos for
[`floaty_chatheads`](https://pub.dev/packages/floaty_chatheads). Each
page shows one feature and keeps its overlay entry point in
`lib/main.dart`.

## Run it

```bash
cd floaty_chatheads/example
flutter run
```

On Android, allow "Display over other apps" when the first demo asks.
iOS needs no setup.

## The demos

| Demo | What it shows |
|---|---|
| Basic (Original) | Show, close and send data in both directions. |
| Messenger Chat | A chat between the app and the overlay. |
| Mini Player | Media controls in the panel, in sync with the app. |
| Quick Actions | Click-through action buttons with a log. |
| Notification Counter | A notification card fed from the app. |
| Timer / Stopwatch | A timer that resizes the panel and keeps laps. |
| Multi-Chathead | Several bubbles in a row, each with its own label. |
| Dashboard (Fullscreen) | A near full screen, scrolling overlay. |
| Messenger (Fullscreen) | The bubble at the top and the chat below it. |
| Features Showcase | Badge count, expand and collapse from code, lifecycle events. |
| Themed Chathead | Colors, border, shadow and the overlay palette. |
| Accessibility / TalkBack | Custom TalkBack and VoiceOver text. |
| Interactive Map | A map overlay with actions, shared state and proxies. |
| Overlay Survival | The overlay outlives the app, queues actions and reconnects (Android). |
| Todo Survival | A todo list that keeps working after the app is closed (Android). |
| GPS Proxy Stream | The app streams locations to the overlay. |
| Sensor Proxy Streams | Two sensor streams at once. |
| Auto-Launch & Persist | A chathead that shows when the user leaves the app (Android). |
| Widget Icons | Any Flutter widget as the bubble or close icon, static or animated. |
| Panel Anchor Playground | Open the panel below, above or wherever it fits. |

## Tests

`integration_test/` drives the gallery on a device. On Android,
`android/app/src/androidTest/` checks what TalkBack reads and that its
actions work:

```bash
cd floaty_chatheads/example/android
./gradlew :app:connectedDebugAndroidTest
```
