// Ruggine by G60

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:client/models/models.dart';

// Business logic to handle API calls
class ApiService {
  static const String baseUrl = 'http://your.api.server/api'; //TODO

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

  // TODO
  // ESEMPIO CON GET ALL CHATS

  // METODI DA IMPLEMENTARE:
  // getChatsForUser, createChat, loadMessagesForChat, sendMessage, getUsers, getInvitations, createInvitation
  static Future<List<Chat>> getChatsForUser(String userId) {
    return _getList('users/$userId/chats', (json) => Chat.fromJson(json));
  }

  static Future<Chat> createChat(Chat chat) {
    return _post(
      'chats',
      chat.toJson(),
          (json) => Chat.fromJson(json),
    );
  }

  // --- MESSAGES ---

  static Future<List<Message>> getMessages(String chatId) {
    return _getList('chats/$chatId/messages', (json) => Message.fromJson(json));
  }

  static Future<Message> sendMessage(Message message) {
    return _post(
      'messages',
      message.toJson(),
          (json) => Message.fromJson(json),
    );
  }

  // --- USERS ---

  static Future<List<User>> getUsers() {
    return _getList('users', (json) => User.fromJson(json));
  }

  // --- INVITATIONS ---

  static Future<List<Invitation>> getInvitations(String chatId) {
    return _getList('chats/$chatId/invitations', (json) => Invitation.fromJson(json));
  }

  static Future<Invitation> createInvitation(Invitation invitation) {
    return _post(
      'invitations',
      invitation.toJson(),
          (json) => Invitation.fromJson(json),
    );
  }
}