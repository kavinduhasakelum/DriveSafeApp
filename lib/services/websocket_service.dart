import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  final WebSocketChannel channel = WebSocketChannel.connect(
    Uri.parse('wss://echo.websocket.events'),
  );

  void sendMessage(String message) {
    channel.sink.add(message);
  }

  Stream get stream => channel.stream;

  void close() {
    channel.sink.close();
  }
}
