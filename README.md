# ki_websocket

WebSocket client for Dart.

## Getting Started

```dart
import 'package:ki_websocket/ki_websocket.dart';

KIWebSocket ws = WebSocket();

ws.onSuccess(() {
print("连接成功");
});

ws.onFailure(() {
print("连接失败");
});

ws.onMessage((data) {
print(data);
});

ws.onClose(() {
print("断开连接");
});

ws.open("ws://127.0.0.1:6656/ws");
```
