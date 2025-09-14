// Ruggine by G60

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'package:client/models/models.dart';

// Change this to change the number of historical messages to be displayed in the chat screen
int numMessages = 10;  // CONSTANT for the moment

// Business logic to handle API calls
// For Android emulator: http://10.0.2.2:8080/api
// For Windows: http://127.0.0.1:8080/api

// Service to handle the API calls to the backend server
// --> See documentation (file API.md) to a better understanding of the endpoints
class ApiService {
  static final String baseUrl = _getBaseUrl();

  static final Dio _dio = Dio(BaseOptions(baseUrl: baseUrl));
  static final CookieJar _cookieJar = CookieJar();
  static CookieJar get cookieJar => _cookieJar;

  static String _getBaseUrl() {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api';  // Android emulator
    } else if (Platform.isWindows) {
      return 'http://127.0.0.1:8080/api';
    }  else {
      return 'http://127.0.0.1:8080/api';  //Default route
    }
  }

  static void init() {
    _dio.interceptors.add(CookieManager(_cookieJar));
  }

  // Helper for GET calls
  static Future<List<T>> _getList<T>(
      String endpoint,
      T Function(Map<String, dynamic>) fromJson,
      ) async {
    final response = await _dio.get('/$endpoint');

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

  // GET the info of the logged user
  static Future<User> loadLoggedUserData() async {
    final response = await _dio.get('/auth/me');

    if (response.statusCode == 200) {
      final json = response.data as Map<String, dynamic>;
      return User.fromJson(json);
    } else if (response.statusCode == 401) {
      throw Exception('Unauthorized: invalid credentials');
    } else {
      throw Exception('Failed to load user data');
    }
  }

  // --- CHAT ---

  // GET all the chats of the logged user
  static Future<List<Chat>> getChatsForUser() {
    return _getList('chats', (json) => Chat.fromJson(json));
  }

  // POST a new chat to the backend database
  static Future<void> createChat(String name, List<int> ids, bool isGroup) async {
    final body = {
      "name": isGroup ? name : "null",
      "is_group": isGroup ? 1 : 0,
      "user_ids": ids,
    };

    try {
      final response = await _dio.post(
        '/chats',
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

  // GET the last [numMessages] messages of a specific chat
  static Future<List<Message>> loadMessagesForChat(int chatId) {
    final endpoint = 'chats/$chatId/messages/$numMessages';
    return _getList(endpoint, (json) => Message.fromJson(json));
  }

  // --- USERS ---

  // GET all the users of the db
  static Future<List<User>> getUsers() {
    return _getList('users', (json) => User.fromJson(json));
  }

  // --- INVITATIONS ---

  // GET all the invitations for the logged user
  static Future<List<Invitation>> getInvitationsForUser() {
    return _getList('invites', (json) => Invitation.fromJson(json));
  }

  // PATCH to accept an invitation, given the invitation id
  static Future<void> acceptInvitation(int inviteId) async {
    final response = await _dio.patch(
      '/invites/$inviteId',
      options: Options(contentType: Headers.jsonContentType),
    );
    if (response.statusCode == 204) {
      return;
    } else if (response.statusCode == 404) {
      throw Exception('Invitation not found');
    } else {
      throw Exception('Server error: ${response.statusCode} - ${response.data}');
    }
  }

  // DELETE to decline an invitation, given the invitation id
  static Future<void> declineInvitation(int inviteId) async {
    final response = await _dio.delete(
      '/invites/$inviteId',
      options: Options(contentType: Headers.jsonContentType),
    );
    if (response.statusCode == 204) {
      return;
    } else if (response.statusCode == 404) {
      throw Exception('Invitation not found');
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

  // GET the users that can be invited to the specified chat (only the valid ones)
  static Future<List<User>> getInvitableUsers(int chatId) {
    return _getList(
      'chats/$chatId/users_to_invite',
          (json) => User.fromJson(json),
    );
  }
}