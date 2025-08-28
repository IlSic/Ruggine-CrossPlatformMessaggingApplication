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
  List<User> _invitableUsers = [];
  List<User> get invitableUsers => _invitableUsers;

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
    //return List.unmodifiable(_chatMessages[chatId] ?? []);
    return List.unmodifiable(_messages);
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

  /// Create a new chat --> Input users id and boolean to distinguish between group chat or not
  Future<void> createChat(String name, List<int> ids, bool isGroup) async {
    await ApiService.createChat(name, ids, isGroup);
  }

  // --- MESSAGE ---

  /// Load all the messages of a specified chat
  Future<void> loadMessagesForChat(int chatId) async {
    //final messagesData = await ApiService.loadMessagesForChat(chatId);
    //Mockd ata:
    _messages = [  //TODO HARDCODED MESSAGES
      Message(id: 1, chatId: chatId, senderUsername: "daddarev", content: 'Ciao a tutti!', timestamp: DateTime.now().subtract(const Duration(minutes: 10))),
      Message(id: 2, chatId: chatId, senderUsername: "ilsic", content: 'Ehi, come va?', timestamp: DateTime.now().subtract(const Duration(minutes: 9))),
      Message(id: 3, chatId: chatId, senderUsername: "pietroj", content: 'Tutto bene, grazie!', timestamp: DateTime.now().subtract(const Duration(minutes: 8))),
      Message(id: 4, chatId: chatId, senderUsername: "daddarev", content: 'Avete visto il nuovo progetto?', timestamp: DateTime.now().subtract(const Duration(minutes: 7))),
      Message(id: 5, chatId: chatId, senderUsername: "ilsic", content: 'Sì, molto interessante!', timestamp: DateTime.now().subtract(const Duration(minutes: 6))),
      Message(id: 6, chatId: chatId, senderUsername: "pietroj", content: 'Mi piace l’idea!', timestamp: DateTime.now().subtract(const Duration(minutes: 5))),
      Message(id: 7, chatId: chatId, senderUsername: "daddarev", content: 'Possiamo iniziare domani?', timestamp: DateTime.now().subtract(const Duration(minutes: 4))),
      Message(id: 8, chatId: chatId, senderUsername: "ilsic", content: 'Per me va bene.', timestamp: DateTime.now().subtract(const Duration(minutes: 3))),
      Message(id: 9, chatId: chatId, senderUsername: "pietroj", content: 'Anche per me.', timestamp: DateTime.now().subtract(const Duration(minutes: 2))),
      Message(id: 10, chatId: chatId, senderUsername: "daddarev", content: 'Perfetto, allora ci aggiorniamo domani!', timestamp: DateTime.now().subtract(const Duration(minutes: 1))),
    ];
  }

  /// Add a new message to the local data structure of messages (using web socket) //TODO
  void addMessage(Message message) {
    _messages.add(message);
  }

  // --- USER ---

  /// Load all the users
  Future<void> loadUsers() async {
    final usersData = await ApiService.getUsers();
    _users = usersData;
  }

  // --- INVITATION ---

  /// Load all the invitations to a specific chat (given the Id)
  Future<void> loadInvitationsForChat(int chatId) async {
    final invitesData = await ApiService.getInvitationsForUser(chatId);
    _invitations = invitesData;
  }

  /// Create a new invite to a chat
  Future<void> createInvitations(int chatId, List<int> userIds) async {
    await ApiService.createInvitations(chatId, userIds);
  }

  /// Load users that can be invited to this chat (excludes already invited/present)
  Future<void> getInvitableUsers(int chatId) async {
    _invitableUsers = await ApiService.getInvitableUsers(chatId);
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