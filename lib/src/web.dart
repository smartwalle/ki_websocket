import 'package:web/web.dart' as html;
import 'dart:typed_data';
import 'dart:js_interop';

import 'package:ki_websocket/ki_websocket.dart';

enum _OpenStatus {
  pending, // 等待建立连接
  success, // 建立连接成功
  failure, // 建立连接失败
}

class WebSocket implements KIWebSocket {
  html.WebSocket? _socket;

  OnSuccess? _onSuccess;
  OnFailure? _onFailure;
  OnClose? _onClose;
  OnMessage? _onMessage;

  _OpenStatus? _openStatus;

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
    close();

    _openStatus = _OpenStatus.pending;
    _socket = html.WebSocket(url);
    _socket!.binaryType = "arraybuffer";

    _socket!.onOpen.first.then((value) {
      _openStatus = _OpenStatus.success;
      if (_onSuccess != null) {
        _onSuccess!();
      }
    });

    _socket!.onError.first.then((value) {
      _openStatus = _OpenStatus.failure;
      if (_onFailure != null) {
        _onFailure!();
      }
      _socket = null;
    });

    _socket!.onClose.first.then((value) {
      if (_onClose != null && _openStatus != _OpenStatus.failure) {
        _onClose!();
      }
    _socket = null;
    });

    _socket!.onMessage.listen((event) {
      if (_onMessage != null) {
        final data = event.data;
        if (data.isA<JSArrayBuffer>()) {
          final buf = (data as JSArrayBuffer).toDart;
          _onMessage!(buf.asUint8List());
        } else if (data.isA<JSString>()) {
          final str = (data as JSString).toDart;
          _onMessage!(str);
        }
      }
    });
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
    _socket?.send(data.toJS);
  }

  @override
  void sendUint8List(Uint8List data) {
    _socket?.send(data.buffer.toJS);
  }

  /// 获取连接状态.
  @override
  KIWebSocketState state() {
    return KIWebSocketState.values[_socket?.readyState ?? 3];
  }
}
