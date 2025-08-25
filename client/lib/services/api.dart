// Ruggine by G60

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:client/models/models.dart';

// Business logic to handle API calls
// For Android emulator: http://10.0.2.2:8080/api
// For Windows: http://127.0.0.1:8080/api

// Service to handle the API calls to the backend server
// --> See documentation (file API.md) to a better understanding of the endpoints
class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080/api';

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

  // GET all the chats of the logged user
  static Future<List<Chat>> getChatsForUser(int userId) {
    return _getList('chats', (json) => Chat.fromJson(json));
  }

  // POST a new chat to the backend database
  static Future<void> createChat(String name, List<int> ids, bool isGroup) async {
    final body = {
      "name": isGroup ? name : null,
      "is_group": isGroup ? 1 : 0,
      "user_ids": ids,
    };

    final response = await _post(
      'chats/new',
      body,
          (json) => json['chatId'],
    );

    // Error handling
    if (response.statusCode == 201) { //Success, nothing to show
      return;
    } else if (response.statusCode == 422) {
      throw Exception('User incompatibility');
    } else if (response.statusCode == 400) {
      throw Exception('Validation error: check data');
    } else if (response.statusCode == 503) {
      throw Exception('Server error: Impossible to create the chat');
    } else {
      throw Exception('Unknown server error: ${response.statusCode}');
    }
  }

  // --- MESSAGES ---

  // GET all the messages of a specific chat
  static Future<List<Message>> loadMessagesForChat(int chatId) {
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

  // PUT to accept or accept an invitation to join a chat
  static Future<void> acceptInvitation(int inviteId) async {
    await _sendInvitationResponse(inviteId, 1);
  }

  // PUT to refuse an invitation
  static Future<void> declineInvitation(int inviteId) async {
    await _sendInvitationResponse(inviteId, 0);
  }

  // Helper method to send the PUT for accepting/refusing an invitation
  static Future<void> _sendInvitationResponse(int inviteId, int status) async {
    final url = Uri.parse('$baseUrl/$inviteId');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'status': status}),
    );

    if (response.statusCode == 204) { //Success, nothing to do
      return;
    } else if (response.statusCode == 503) {
      throw Exception('Server validation error');
    } else {
      throw Exception('Server generic error: ${response.statusCode} - ${response.body}');
    }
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