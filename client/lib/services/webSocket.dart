// Ruggine by G60

import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;

// Callback to handle all the messages arrived in the channel stream
typedef OnMessageCallback = void Function(String chatId, dynamic message);

// Service to handle the web socket stream
// Used by ChatRepository to provide to UI the user information's regarding the open chats
class WebSocketService {

  // List of all the channels
  final Map<String, WebSocketChannel> _channels = {};
  late OnMessageCallback onMessage;

  WebSocketService({required this.onMessage});

  // Function to connect to a specific chat, given his id
  void connectToChat(String chatId) {
    if (_channels.containsKey(chatId)) return;

    final channel = WebSocketChannel.connect(
      Uri.parse('wss://myserver.com/ws/chat/$chatId'), //TODO CHANGE THIS WITH SERVER
    );

    _channels[chatId] = channel;

    channel.stream.listen(
          (data) {
        print("Message received on $chatId: $data");  // Remove this log?
        onMessage(chatId, data);
      },
      onError: (e) => print("Error on chat $chatId: $e"),
      onDone: () => print("WebSocket closed for $chatId"),
    );
  }

  // Send a new message to the corresponding chat id channel
  void sendMessage(String chatId, String message) {
    final channel = _channels[chatId];
    if (channel != null) {
      print("Sending message to $chatId: $message"); // Remove this log?
      channel.sink.add(message);
    } else {
      print("No WebSocket connection for chat $chatId");
    }
  }

  // Close the connection to all the open web sockets
  void disconnectAll() {
    for (var channel in _channels.values) {
      channel.sink.close(status.goingAway);
    }
    _channels.clear();
  }

  // Close a specific chat, given the id provided in input
  void disconnectChat(String chatId) {
    final channel = _channels[chatId];
    if (channel != null) {
      channel.sink.close(status.goingAway);
      _channels.remove(chatId);
    }
  }
}


