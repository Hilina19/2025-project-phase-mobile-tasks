import 'dart:async'; // <-- CORRECTED IMPORT
import 'package:socket_io_client/socket_io_client.dart'
    as IO; // <-- CORRECTED IMPORT
import 'package:shared_preferences/shared_preferences.dart';
import 'package:start_up/features/chat/data/models/message_model.dart';
import 'package:start_up/features/chat/domain/entities/message.dart';

Future<String> getAuthToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('auth_token') ?? '';
}

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;

  final StreamController<Message> _messageStreamController =
      StreamController<Message>.broadcast();
  Stream<Message> get messageStream => _messageStreamController.stream;

  Future<void> connect() async {
    if (_socket?.connected ?? false) {
      print("SOCKET_SERVICE: Socket is already connected.");
      return;
    }

    final token = await getAuthToken();
    const url = 'wss://g5-flutter-learning-path-be-tvum.onrender.com';
    _socket = IO.io(url, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': true,
      'auth': {'token': 'Bearer $token'},
    });

    _socket!.onConnect((_) {
      print('SOCKET_SERVICE_DEBUG: >>> CONNECTED TO SERVER SUCCESSFULLY <<<');

      _socket!.on('message:received', (data) {
        print('SOCKET_SERVICE_DEBUG: >>> MESSAGE RECEIVED FROM SERVER <<<');
        print('SOCKET_SERVICE_DEBUG: Raw Data: $data');
        try {
          final message = MessageModel.fromJson(data);
          _messageStreamController.add(message);
          print(
            'SOCKET_SERVICE_DEBUG: Message parsed and added to stream successfully.',
          );
        } catch (e) {
          print("SOCKET_SERVICE_DEBUG: !!! ERROR PARSING MESSAGE: $e !!!");
        }
      });

      _socket!.on('message:delivered', (data) {
        print(
          'SOCKET_SERVICE_DEBUG: >>> MESSAGE DELIVERED CONFIRMATION RECEIVED <<<',
        );
        print('SOCKET_SERVICE_DEBUG: Delivered Data: $data');
        try {
          final message = MessageModel.fromJson(data);
          _messageStreamController.add(message);
          print(
            'SOCKET_SERVICE_DEBUG: Delivered message added to stream successfully.',
          );
        } catch (e) {
          print(
            "SOCKET_SERVICE_DEBUG: !!! ERROR PARSING DELIVERED MESSAGE: $e !!!",
          );
        }
      });
    });

    _socket!.onDisconnect(
      (_) => print('SOCKET_SERVICE_DEBUG: --- DISCONNECTED ---'),
    );
    _socket!.onError(
      (error) => print('SOCKET_SERVICE_DEBUG: !!! SOCKET ERROR: $error !!!'),
    );
  }

  void sendMessage({required String chatId, required String content}) {
    if (_socket == null || !_socket!.connected) {
      print(
        "SOCKET_SERVICE_DEBUG: !!! Cannot send message, socket is not connected. !!!",
      );
      return;
    }
    final payload = {"chatId": chatId, "content": content, "type": "text"};
    _socket!.emit('message:send', payload);
    print(
      'SOCKET_SERVICE_DEBUG: >>> SENT MESSAGE TO SERVER >>> Payload: $payload',
    );
  }

  void dispose() {
    _socket?.dispose();
    _messageStreamController.close();
  }
}
