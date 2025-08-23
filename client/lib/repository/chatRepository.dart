// Ruggine by G60

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/api.dart';
import '../models/models.dart';
import '../services/webSocket.dart';

// BUSINESS LOGIC:
class ChatRepository extends ChangeNotifier{

  List<Chat> _chats = [];
  List<Message> _messages = [];
  List<User> _users = [];
  List<Invitation> _invitations = [];

  // Map of messages given chat ids
  final Map<int, List<Message>> _chatMessages = {};

  // --- WEB SERVER SOCKET FEATURES ---
  // Reference to the web socket service
  final WebSocketService _wsService;
  ChatRepository(this._wsService) {
    _wsService.onMessage = _onMessageReceived;
  }

  // Connect to all chats
  Future<void> connectToAllChats() async {
    for (var chat in _chats) {
      _chatMessages[chat.id] = [];
      _wsService.connectToChat(chat.id);
    }
  }

  // Callback to handle all the messages arrived in the channel stream
  // It updates the _chatMessages
  void _onMessageReceived(int chatId, dynamic raw) {
    try {
      final data = jsonDecode(raw);
      final message = Message.fromJson(data);  //TODO Add checkers
      _chatMessages[chatId]?.add(message);
      _messages.add(message); // OPTIONAL (CHECK)
      notifyListeners();
    } catch (e) {
      print("Error in parsing the received message $chatId: $e");
    }
  }

  void sendMessage(Message message) {
    _wsService.sendMessage(message.chatId, jsonEncode(message.toJson()));
    _chatMessages[message.chatId]?.add(message);
    _messages.add(message); // OPTIONAL (CHECK)
  }
  // ---------------------------------

  // --- GETTERS (readonly copies) ---
  List<Chat> get chats => List.unmodifiable(_chats);
  List<Message> get messages => List.unmodifiable(_messages);
  List<User> get users => List.unmodifiable(_users);
  List<Invitation> get invitations => List.unmodifiable(_invitations);

  // Expose all the messages given a specific chat id
  List<Message> getMessagesForChat(int chatId) {
    return List.unmodifiable(_chatMessages[chatId] ?? []);
  }

  // --- CHAT ---

  /// Load all the chats given the user
  Future<void> loadChatsForUser(int userId) async {
    final chatsData = await ApiService.getChatsForUser(userId);
    _chats = chatsData;
  }

  Future<void> loadInvitationsForUser(int userId) async {
    final invitationsData = await ApiService.getInvitationsForUser(userId);
    _invitations = invitationsData;
  }


  /// Create a new chat --> Input users id
  /// Da rivedere --> Si potrebbe creare tutta la chat a lato backend inviando solamente lista di ids e nome chat??
  /// TODO
  Future<Chat?> createChat(List<String> ids) async {
    // final newChat = await ApiService.createChat(chat);
    // _chats.add(newChat);
    return null;
  }

  // --- MESSAGE ---

  /// Load all the messages of a specified chat
  Future<void> loadMessagesForChat(String chatId) async {
    final messagesData = await ApiService.loadMessagesForChat(chatId);
    _messages = messagesData;
  }

  /// Add a new message to the local data structure of messages (using web socket) //TODO
  void addMessage(Message message) {
    _messages.add(message);
  }

  // --- USER ---

  /// Load all the users
  Future<void> loadUsers() async {
    //final usersData = await ApiService.getUsers();
    //_users = usersData;
    // Mock data to test
    _users = [
      User(id: "1", username: "Corrosco", name: "Canna", surname: "Trinchieri", age: 22),
      User(id: "2", username: "Manano", name: "Alberto", surname: "Nuzzaci", age: 22),
      User(id: "3", username: "FromHere", name: "Simone", surname: "Carraio", age: 22),
      User(id: "4", username: "CCCCC", name: "Ternco", surname: "FENOLo", age: 22),
    ];
  }

  // --- INVITATION ---

  /// Load all the invitations to a specific chat (given the Id)
  Future<void> loadInvitationsForChat(int chatId) async {
    final invitesData = await ApiService.getInvitationsForUser(chatId);
    _invitations = invitesData;
  }

  /// Create a new invite to a chat
  Future<Invitation> createInvitation(Invitation invitation) async {
    final inv = await ApiService.createInvitation(invitation);
    _invitations.add(inv);
    return inv;
  }

  /// Accept an invitation
  Future<void> acceptInvitation(int id) async {
    await ApiService.acceptInvitation(id);

    // Local removal of the invitation from the list
    //_invitations.removeWhere((inv) => inv.id == id);
  }

  /// Refuse an invitation
  Future<void> declineInvitation(int id) async {
    await ApiService.declineInvitation(id);

    // Local removal of the invitation from the list
    //_invitations.removeWhere((inv) => inv.id == id);
  }

  // --- UTILS ---

  /// Find all the users that belongs to a specific chat (given chat Id)
  List<User> getUsersForChat(String chatId) {
    // supponendo che ApiService abbia metodo per utenti per chat
    return _users.where((u) => /* //TODO logica per verificare se u è in chatId */ true).toList();
  }
}