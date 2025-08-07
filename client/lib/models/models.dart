// Ruggine by G60

import '../services/api.dart';

// REPOSITORY CLASSES:
// **************************************************************************
// Class for message
class Message {
  final String id;
  final String chatId;
  final String senderId;
  final DateTime timestamp;
  final String content;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chat_id'],
      senderId: json['sender_id'],
      timestamp: DateTime.parse(json['timestamp']),
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'chat_id': chatId,
    'senderId': senderId,
    'timestamp': timestamp,
    'content': content,
  };
}

// **************************************************************************
// Class for user
class User {
  final String id;
  final String username;
  final String name;
  final String surname;
  final int age;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.surname,
    required this.age,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      name: json['name'],
      surname: json['surname'],
      age: json['age'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'name': name,
    'surname': surname,
    'age': age,
  };
}

// **************************************************************************
// Class for chat (could be private or a group chat)
class Chat {
  final String id;
  final String type;
  final DateTime creationDate;

  Chat({
    required this.id,
    required this.type,
    required this.creationDate,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      type: json['type'],
      creationDate: DateTime.parse(json['creation_date']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'creation_date': creationDate.toIso8601String(),
  };
}

// **************************************************************************
// Class for invitation
class Invitation {
  final int id;
  final String chatId;
  final String creatorId;
  final DateTime timestamp;

  Invitation({
    required this.id,
    required this.chatId,
    required this.creatorId,
    required this.timestamp,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) {
    return Invitation(
      id: json['id'],
      chatId: json['id_chat'],
      creatorId: json['creator'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_chat': chatId,
    'creator': creatorId,
    'timestamp': timestamp.toIso8601String(),
  };
}

// BUSINESS LOGIC:
class ChatModel {

  List<Chat> _chats = [];
  List<Message> _messages = [];
  List<User> _users = [];
  List<Invitation> _invitations = [];

  // --- GETTERS (readonly copies) ---
  List<Chat> get chats => List.unmodifiable(_chats);
  List<Message> get messages => List.unmodifiable(_messages);
  List<User> get users => List.unmodifiable(_users);
  List<Invitation> get invitations => List.unmodifiable(_invitations);

  // --- CHAT ---

  /// Load all the chats given the user
  Future<void> loadChatsForUser(String userId) async {
    final chatsData = await ApiService.getChatsForUser(userId);
    _chats = chatsData;
  }

  /// Create a new chat
  Future<Chat> createChat(Chat chat) async {
    final newChat = await ApiService.createChat(chat);
    _chats.add(newChat);
    return newChat;
  }

  // --- MESSAGE ---

  /// Load all the messages of a specified chat
  Future<void> loadMessagesForChat(String chatId) async {
    final messagesData = await ApiService.getMessages(chatId);
    _messages = messagesData;
  }

  /// Add a new message to the local data structure of messages (using web socket) //TODO
  void addMessage(Message message) {
    _messages.add(message);
  }

  /// Send a message to a server (using web socket) //TODO
  Future<Message> sendMessage(Message message) async {
    final sentMsg = await ApiService.sendMessage(message);
    _messages.add(sentMsg);
    return sentMsg;
  }

  // --- USER ---

  /// Load all the users
  Future<void> loadUsers() async {
    final usersData = await ApiService.getUsers();
    _users = usersData;
  }

  // --- INVITATION ---

  /// Load all the invitations to a specific chat (given the Id)
  Future<void> loadInvitationsForChat(String chatId) async {
    final invitesData = await ApiService.getInvitations(chatId);
    _invitations = invitesData;
  }

  /// Create a new invite to a chat
  Future<Invitation> createInvitation(Invitation invitation) async {
    final inv = await ApiService.createInvitation(invitation);
    _invitations.add(inv);
    return inv;
  }

  // --- UTILS ---

  /// Find all the users that belongs to a specific chat (given chat Id)
  List<User> getUsersForChat(String chatId) {
    // supponendo che ApiService abbia metodo per utenti per chat
    return _users.where((u) => /* //TODO logica per verificare se u è in chatId */ true).toList();
  }
}



