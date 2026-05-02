import 'package:showphaze/network/client/api_url.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketClient {
  io.Socket? socket;
  static SocketClient? _instance;

  // https://v339vv24-8000.inc1.devtunnels.ms
  SocketClient._internal(String url, {String? userId}) {
    final options = (userId != null && userId.isNotEmpty)
        ? io.OptionBuilder()
            .setTransports(['websocket']) // for Flutter or Dart VM
            .disableAutoConnect() // disable auto-connection
            .setQuery({'userId': userId})
            .build()
        : io.OptionBuilder()
            .setTransports(['websocket']) // for Flutter or Dart VM
            .disableAutoConnect() // disable auto-connection
            .build();

    socket = io.io(url, options);
    socket!.connect();
  }

  static SocketClient get instance {
    _instance ??= SocketClient._internal(ApiUrls.socketUrl);
    return _instance!;
  }

  /// Create a new instance with a userId passed in connection options
  factory SocketClient.withUserId(String userId) {
    return SocketClient._internal(ApiUrls.socketUrl, userId: userId);
  }

  /// Reset the singleton instance and close the socket connection
  /// This should be called during logout to ensure a fresh connection on next login
  static void reset() {
    _instance?.socket?.close();
    _instance?.socket?.dispose();
    _instance = null;
  }
}
