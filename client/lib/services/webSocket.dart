// Ruggine by G60

import 'dart:convert';
import 'dart:io';

import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

import '../models/models.dart';
import 'api.dart';

// Callback to handle all the messages arrived in the channel stream
typedef OnMessageCallback = void Function(int chatId, Message message);

// Service to handle the web socket stream
// Used by ChatRepository to provide to UI the user information's regarding the open chats
class WebSocketService {

  // WebSocket features
  final String socketUrl = _getSocketUrl();
  late final WebSocketChannel _channel;
  late OnMessageCallback onMessage;

  static String _getSocketUrl() {
    if (Platform.isAndroid) {
      return 'ws://10.0.2.2:8080/ws';  //Android emulator
    } else if (Platform.isWindows) {
      return 'ws://127.0.0.1:8080/ws';  // Windows
    } else {
      return 'ws://localhost:8080/ws'; //Default
    }
  }

  bool _isConnected = false;

  WebSocketService({required this.onMessage});

  // Function to connect to the global web socket of the application
  Future<void> connect() async {
    if (_isConnected) return;

    final uri = Uri.parse(socketUrl);

    final uriForCookies = Platform.isAndroid
        ? Uri.parse('http://10.0.2.2:8080')
        : Uri.parse('http://127.0.0.1:8080');

    // Getting the session cookies from ApiService and listen for new updates
    final cookies = await ApiService.cookieJar.loadForRequest(uriForCookies);

    // Creation of the header using the authentication cookie
    final cookieHeader = cookies.map((c) => '${c.name}=${c.value}').join('; ');

    // Connection with the ws using the header
    _channel = IOWebSocketChannel.connect(
      uri,
      headers: {
        'Cookie': cookieHeader,
      },
    );

    _isConnected = true;

    // When a message is received, we parse the new message into a Message entity.
    _channel.stream.listen(
          (data) {

        try {
          final decoded = jsonDecode(data);

          final message = Message.fromJson(decoded);
          final int chatId = message.chatId;

          onMessage(chatId, message);
        } catch (e) {
          print('Parsing error in web socket connection: $e');
        }
      },
      onError: (e) { // if a fatal error occurs
        print('WebSocket generic error: $e');
        _isConnected = false;
      },
      onDone: () {  // if the server closes the connection
        print('Closed WebSocket.');
        _isConnected = false;
      },
    );
  }

  // Send a new message to the corresponding chat id channel
  void sendMessage(int chatId, String text) {
    if (!_isConnected) {
      print('Web Socket not connected. Impossible to send the message');
      return;
    }

    final message = jsonEncode({
      'chat_id': chatId,
      'text': text,
    });

    print('Sending message: $message');
    _channel.sink.add(message);
  }

  // Close the connection
  void disconnect() {
    if (_isConnected) {
      _channel.sink.close(status.goingAway);
      _isConnected = false;
    }
  }

  // Returns the state of the connection
  bool isConnected() => _isConnected;
}


