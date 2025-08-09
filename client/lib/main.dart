import 'package:client/repository/chatRepository.dart';
import 'package:client/view/loginViewModel.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import 'view/chatViewModel.dart';
import 'view/homeViewModel.dart';
import 'models/models.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        Provider<ChatRepository>(
          create: (_) => ChatRepository(),  //Creation of an istance of the ChatRepository
        ),
        ChangeNotifierProvider<HomeViewModel>(  //Injecting the ChatRepository in the respective viewModel
          create: (context) => HomeViewModel(
            Provider.of<ChatRepository>(context, listen: false),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ruggine Application',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
      ),
      home: const LoginScreen(),
    );
  }
}
