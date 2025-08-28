// Ruggine by G60

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'package:client/models/models.dart';

// Business logic to handle API calls
// For Android emulator: http://10.0.2.2:8080/api
// For Windows: http://127.0.0.1:8080/api

// Service to handle the API calls to the backend server
// --> See documentation (file API.md) to a better understanding of the endpoints
class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8080/api';

  static final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));
  static final CookieJar _cookieJar = CookieJar();

  static void init() {
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  // Helper for GET calls
  static Future<List<T>> _getList<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson,
      ) async {
    final response = await _dio.get('/$endpoint');

    print(response.statusCode);
    if (response.statusCode == 200) {
      final List jsonList = response.data;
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
    final response = await _dio.post(
      '/$endpoint',
      data: body,
      options: Options(contentType: Headers.jsonContentType),
    );

    print(response.statusCode);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return fromJson(response.data);
    } else {
      throw Exception('Failed to post to $endpoint');
    }
  }

  // --- LOGIN ---
  // Function to perform login, given user credentials
  static Future<bool> login(String username, String password) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          "username": username,
          "password": password,
        },
        options: Options(
          contentType: Headers.jsonContentType,
          followRedirects: false,
          validateStatus: (status) => status! < 500,
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Login error: $e');
      return false;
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

    try {
      final response = await _dio.post(
        '/chats/new',
        data: body,
        options: Options(contentType: Headers.jsonContentType),
      );
      if (response.statusCode == 201) return;
      if (response.statusCode == 422) {
        throw Exception('User incompatibility');
      } else if (response.statusCode == 400) {
        throw Exception('Validation error: check data');
      } else if (response.statusCode == 503) {
        throw Exception('Server error: Impossible to create the chat');
      } else {
        throw Exception('Unknown server error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error creating chat: $e');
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
    final response = await _dio.put(
      '/$inviteId',
      data: {'status': status},
      options: Options(contentType: Headers.jsonContentType),
    );

    if (response.statusCode == 204) {
      return;
    } else if (response.statusCode == 503) {
      throw Exception('Server validation error');
    } else {
      throw Exception('Server error: ${response.statusCode} - ${response.data}');
    }
  }

  // POST new invitations for a single or multiple users
  static Future<void> createInvitations(int chatId, List<int> userIds) async {
    final response = await _dio.post(
      '/chats/$chatId/invites',
      data: {
        "receiver_ids": userIds,
      },
      options: Options(contentType: Headers.jsonContentType),
    );

    // We only check the returned status code
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to create invitations');
    }
  }

  // GET the users that can be invited to the specified chat (only he valid ones)
  static Future<List<User>> getInvitableUsers(int chatId) {
    return _getList(
      'chats/$chatId/users_to_invite',
          (json) => User.fromJson(json),
    );
  }
}