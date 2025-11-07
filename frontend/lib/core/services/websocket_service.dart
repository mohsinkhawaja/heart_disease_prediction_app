import 'dart:convert';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'logger_service.dart';

typedef WSMessageHandler = void Function(Map<String, dynamic> message);

class WebSocketService extends GetxService {
  final LoggerService _logger = Get.find<LoggerService>();
  WebSocketChannel? _channel;
  final _connected = false.obs;
  final List<WSMessageHandler> _handlers = [];

  bool get isConnected => _connected.value;

  void connect({String url = 'ws://localhost:8000/ws/updates'}) {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
      _connected.value = true;
      _channel!.stream.listen(
        (event) {
          try {
            final data = json.decode(event);
            if (data is Map<String, dynamic>) {
              for (final h in _handlers) {
                h(data);
              }
            }
          } catch (e) {
            _logger.e('WS message parse error', tag: 'WebSocket', error: e);
          }
        },
        onError: (e) {
          _logger.e('WebSocket error', tag: 'WebSocket', error: e);
          _connected.value = false;
        },
        onDone: () {
          _connected.value = false;
        },
      );
    } catch (e) {
      _logger.e('WebSocket connection failed', tag: 'WebSocket', error: e);
    }
  }

  void addHandler(WSMessageHandler handler) => _handlers.add(handler);
  void removeHandler(WSMessageHandler handler) => _handlers.remove(handler);

  void send(Map<String, dynamic> data) {
    if (!isConnected) return;
    _channel?.sink.add(json.encode(data));
  }

  @override
  void onClose() {
    _channel?.sink.close(status.normalClosure);
    super.onClose();
  }
}
