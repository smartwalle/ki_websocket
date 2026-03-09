import 'dart:io' as io;
import 'dart:typed_data';

import 'package:ki_websocket/ki_websocket.dart';

class WebSocket implements KIWebSocket {
  io.WebSocket? _socket;

  OnSuccess? _onSuccess;
  OnFailure? _onFailure;
  OnClose? _onClose;
  OnMessage? _onMessage;

  /// 建立 WebSocket 连接成功的回调.
  @override
  void onSuccess(OnSuccess callback) {
    _onSuccess = callback;
  }

  /// 建立 WebSocket 连接失败的回调.
  @override
  void onFailure(OnFailure callback) {
    _onFailure = callback;
  }

  /// WebSocket 关闭的回调.
  @override
  void onClose(OnClose callback) {
    _onClose = callback;
  }

  /// 接收到 WebSocket 消息的回调.
  @override
  void onMessage(OnMessage callback) {
    _onMessage = callback;
  }

  /// 建立 WebSocket 连接.
  @override
  void open(String url) {
    _open(url);
  }

  void _open(String url) async {
    close();

    try {
      _socket = await io.WebSocket.connect(url);

      if (_socket!.readyState == io.WebSocket.open) {
        if (_onSuccess != null) {
          _onSuccess!();
        }
      }

      _socket!.listen(
        (event) {
          if (_onMessage != null) {
            _onMessage!(event);
          }
        },
        onDone: () {
          if (_onClose != null) {
            _onClose!();
          }
          _socket = null;
        },
      );
    } catch (e) {
      if (_onFailure != null) {
        _onFailure!();
      }
      _socket = null;
    }
  }

  /// 关闭 WebSocket 连接.
  @override
  void close() {
    _socket?.close();
    _socket = null;
  }

  /// 发送数据.
  @override
  void send(String data) {
    _socket?.add(data);
  }

  @override
  void sendUint8List(Uint8List data) {
    _socket?.addUtf8Text(data.toList());
  }

  /// 获取连接状态.
  @override
  KIWebSocketState state() {
    return KIWebSocketState.values[_socket?.readyState ?? 3];
  }
}
