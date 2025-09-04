// Ruggine by G60

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/api.dart';
import '../models/models.dart';
import '../services/webSocket.dart';

// BUSINESS LOGIC:
class ChatRepository extends ChangeNotifier{

  // Data lists
  List<Chat> _chats = [];
  List<User> _users = [];
  List<Invitation> _invitations = [];
  List<User> _invitableUsers = [];

  // Logged user information's
  int? _loggedUserId;  //TODO Hardcoded for the moment

  // Map of messages given chat ids --> For HOME screen
  final Map<int, List<Message>> _chatMessages = {};

  // All the messages of the chat that is currently shown to the user --> For CHAT screen
  List<Message> _messages = [];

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

  // Function to get the authenticated user credentials
  Future<void> loadLoggedUserData() async {
    User tempUser = await ApiService.loadLoggedUserData();
    _loggedUserId = tempUser.id;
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
  List<User> get invitableUsers => _invitableUsers;
  int? get loggedUserId => _loggedUserId;

  // Expose all the messages given a specific chat id
  List<Message> getMessagesForChat(int chatId) {
    return List.unmodifiable(_chatMessages[chatId] ?? []);
  }

  // --- CHAT ---

  /// Load all the chats given the user
  Future<void> loadChatsForUser() async {
    final chatsData = await ApiService.getChatsForUser();
    _chats = chatsData;
  }

  Future<void> loadInvitationsForUser() async {
    final invitationsData = await ApiService.getInvitationsForUser();
    _invitations = invitationsData;
  }

  /// Create a new chat --> Input users id and boolean to distinguish between group chat or not
  Future<void> createChat(String name, List<int> ids, bool isGroup) async {
    await ApiService.createChat(name, ids, isGroup);
  }

  // --- MESSAGE ---

  /// Load all the messages of a specified chat
  Future<void> loadMessagesForChat(int chatId) async {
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
    final usersData = await ApiService.getUsers();
    _users = usersData;
  }

  // --- INVITATION ---

  /// Load all the invitations to a specific chat (given the Id)
  Future<void> loadInvitationsForChat(int chatId) async {
    final invitesData = await ApiService.getInvitationsForUser();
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