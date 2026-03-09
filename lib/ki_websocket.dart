import 'dart:typed_data';

export 'package:ki_websocket/src/web.dart' if (dart.library.io) 'package:ki_websocket/src/io.dart';

typedef OnSuccess = void Function();
typedef OnFailure = void Function();
typedef OnClose = void Function();
typedef OnMessage = void Function(dynamic data);

abstract class KIWebSocket {
  /// 建立 WebSocket 连接成功的回调.
  void onSuccess(OnSuccess callback);

  /// 建立 WebSocket 连接失败的回调.
  void onFailure(OnFailure callback);

  /// WebSocket 关闭的回调.
  void onClose(OnClose callback);

  /// 接收到 WebSocket 消息的回调.
  void onMessage(OnMessage callback);

  /// 建立 WebSocket 连接.
  void open(String url);

  /// 关闭 WebSocket 连接.
  void close();

  /// 发送数据.
  void send(String data);

  void sendUint8List(Uint8List data);

  /// 获取连接状态.
  KIWebSocketState state();
}

enum KIWebSocketState {
  /// 连接中
  connecting,

  /// 已连接
  open,

  /// 关闭中
  closing,

  /// 已关闭
  closed,
}
