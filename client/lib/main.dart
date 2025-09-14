// Ruggine by G60

/*
 Main entrypoint for Ruggine Online Chat application.
 See documentation for a better understanding.
 Front-end code written by Davide Reverberi
*/

import 'package:client/services/api.dart';
import 'package:client/services/webSocket.dart';
import 'package:client/view/loginViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'view/homeViewModel.dart';
import 'repository/chatRepository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService.init();
  runApp(const RuggineApp());
}

class RuggineApp extends StatelessWidget {
  const RuggineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 1. WebSocketService - Singleton con callback impostata dal ChatRepository
        Provider<WebSocketService>(
          create: (_) => WebSocketService(onMessage: (chatId, msg) {}),
        ),

        // 2. ChatRepository - dipende da WebSocketService
        ChangeNotifierProvider<ChatRepository>(
          create: (context) {
            final wsService = Provider.of<WebSocketService>(context, listen: false);
            return ChatRepository(wsService);
          },
        ),

        // 3. HomeViewModel - dipende dal ChatRepository
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) {
            final repo = Provider.of<ChatRepository>(context, listen: false);
            return HomeViewModel(repo);
          },
        ),
      ],
      child: MaterialApp(
        title: 'Ruggine Application',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        home: const LoginScreen(),
      ),
    );
  }
}
