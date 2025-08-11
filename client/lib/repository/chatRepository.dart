// Ruggine by G60

import '../services/api.dart';
import '../models/models.dart';

// BUSINESS LOGIC:
class ChatRepository {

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
    //final chatsData = await ApiService.getChatsForUser(userId);
    //_chats = chatsData;
    _chats = [
      Chat(id: "1", name: "Chat with Ugo Tognazzi", type: "p", creationDate: DateTime.now()),
      Chat(id: "1", name: "El Gruppo de dios", type: "g", creationDate: DateTime.now()),
      Chat(id: "1", name: "Chat with Mancuso Calro", type: "p", creationDate: DateTime.now()),
    ];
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