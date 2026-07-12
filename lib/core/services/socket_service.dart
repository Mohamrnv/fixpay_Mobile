import 'package:socket_io_client/socket_io_client.dart' as io;
import 'package:fixpay_app/core/constants/api_constants.dart';
import 'package:fixpay_app/core/services/storage_service.dart';

class SocketService {
  io.Socket? _socket;
  final StorageService _storage;

  SocketService(this._storage);

  Future<void> connect() async {
    final token = await _storage.getToken();
    if (token == null) return;

    _socket = io.io(
      ApiConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket'])
          .setAuth({'token': token})
          .enableAutoConnect()
          .enableReconnection()
          .build(),
    );

    _socket!.onConnect((_) {
      // ignore: avoid_print
      print('[Socket] Connected');
    });

    _socket!.onDisconnect((_) {
      // ignore: avoid_print
      print('[Socket] Disconnected');
    });

    _socket!.onError((error) {
      // ignore: avoid_print
      print('[Socket] Error: $error');
    });
  }

  void onNewMessage(Function(dynamic) callback) {
    _socket?.on('newMessage', callback);
  }

  void sendMessage({required String to, required String message}) {
    _socket?.emit('sendMessage', {'to': to, 'message': message});
  }

  void onLocationUpdated(Function(dynamic) callback) {
    _socket?.on('locationUpdated', callback);
  }

  void updateLocation({
    required double lat,
    required double lng,
    required String taskId,
    required String customerId,
  }) {
    _socket?.emit('updateLocation', {
      'lat': lat,
      'lng': lng,
      'taskId': taskId,
      'customerId': customerId,
    });
  }

  void onTrackingStarted(Function(dynamic) callback) {
    _socket?.on('trackingStarted', callback);
  }

  void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
  }

  bool get isConnected => _socket?.connected ?? false;
}
