import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/app_config.dart';

class QueueWsService {
  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _disposed = false;
  bool isConnected = false;

  void Function(bool connected)? onConnectionChange;
  void Function(Map<String, dynamic> event)? onEvent;

  String _baseUrl = '';

  void connect(String baseUrl) {
    _baseUrl = baseUrl;
    _disposed = false;
    _open();
  }

  void reconnect(String newBaseUrl) {
    _baseUrl = newBaseUrl;
    _cleanupSocket();
    if (!_disposed) _open();
  }

  void _open() {
    if (_disposed || _baseUrl.isEmpty) return;
    _cleanupSocket();

    try {
      final wsUri = Uri.parse(AppConfig.wsUrlFromBase(_baseUrl));
      _channel = WebSocketChannel.connect(wsUri);

      _setConnected(true);
      _channel!.sink.add(jsonEncode({'type': 'join', 'room': 'global'}));

      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        try {
          _channel?.sink.add(jsonEncode({'type': 'ping'}));
        } catch (_) {}
      });

      _channel!.stream.listen(
        (raw) {
          try {
            final msg = jsonDecode(raw.toString()) as Map<String, dynamic>;
            if (msg['type'] == 'pong') return;
            onEvent?.call(msg);
          } catch (_) {}
        },
        onDone: _scheduleReconnect,
        onError: (_) => _scheduleReconnect(),
        cancelOnError: true,
      );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void _setConnected(bool value) {
    if (isConnected == value) return;
    isConnected = value;
    onConnectionChange?.call(value);
  }

  void _scheduleReconnect() {
    _setConnected(false);
    _cleanupSocket();
    if (_disposed) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), _open);
  }

  void _cleanupSocket() {
    _pingTimer?.cancel();
    _pingTimer = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
  }

  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _cleanupSocket();
  }
}
