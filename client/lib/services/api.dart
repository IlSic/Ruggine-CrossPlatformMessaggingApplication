// Ruggine by G60

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:client/models/models.dart';

// Business logic to handle API calls
// For Android emulator: http://10.0.2.2:8080/api
// For Windows: http://127.0.0.1:8080/api

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080/api';  //http://10.0.2.2:8080/ per emulatore android

  // Helper for GET calls
  static Future<List<T>> _getList<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson,
      ) async {
    final response = await http.get(Uri.parse('$baseUrl/$endpoint'));

    if (response.statusCode == 200) {
      final List jsonList = json.decode(response.body);
      return jsonList.map((jsonItem) => fromJson(jsonItem)).toList();
    } else {
      throw Exception('Failed to load $endpoint');
    }
  }

  // Helper for POST Calls
  static Future<T> _post<T>(
      String endpoint,
      Map<String, dynamic> body,
      T Function(Map<String, dynamic>) fromJson,
      ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> jsonMap = json.decode(response.body);
      return fromJson(jsonMap);
    } else {
      throw Exception('Failed to post to $endpoint');
    }
  }

  // --- CHAT ---

  // METODI DA IMPLEMENTARE:
  // sendMessage, createInvitation

  // GET all the chats of the logged user
  static Future<List<Chat>> getChatsForUser(int userId) {
    return _getList('chats', (json) => Chat.fromJson(json));
  }

  // POST a new chat to the backend database
  static Future<Chat> createChat(String name, List<int> ids, bool isGroup) {
    final body = {
      "name": name,
      "is_group": isGroup ? 1 : 0,
      "user_ids": ids,
    };
    return _post(
      'chats/new',
      body,
            (json) => json['chatId']
    );
  }

  // --- MESSAGES ---

  // GET all the messages of a specific chat
  static Future<List<Message>> loadMessagesForChat(String chatId) {
    return _getList('$chatId/messages', (json) => Message.fromJson(json));
  }

  // --- USERS ---

  // GET all the users of the db
  static Future<List<User>> getUsers() {
    return _getList('users', (json) => User.fromJson(json));
  }

  // --- INVITATIONS ---

  // GET all the invitations for the logged user
  static Future<List<Invitation>> getInvitationsForUser(int userId) {
    return _getList('invites', (json) => Invitation.fromJson(json));
  }

  //TODO --> ADD ROUTE TO ACCEPT INVITATION AND REFUSE (PATCH? PUT?)

  static Future<void> acceptInvitation(int id) async {
    //await http.post(Uri.parse('$baseUrl/invitations/$id/accept'));
  }

  static Future<void> declineInvitation(int id) async {
    //await http.post(Uri.parse('$baseUrl/invitations/$id/decline'));
  }

  // POST a new invitation for a user
  //TODO --> Vedi API
  static Future<Invitation> createInvitation(Invitation invitation) {
    return _post(
      'invitations',
      invitation.toJson(),
          (json) => Invitation.fromJson(json),
    );
  }
}