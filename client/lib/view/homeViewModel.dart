import 'package:client/repository/chatRepository.dart';
import 'package:client/view/chatViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';


class HomeViewModel extends ChangeNotifier {
  final ChatRepository _repo;

  List<User> _users = [];
  List<User> get users => _users;

  HomeViewModel(this._repo);

  Future<void> loadUsers() async {
    await _repo.loadUsers();
    _users = _repo.users;
    print(_users);
    notifyListeners();  // UI notification
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeVM = Provider.of<HomeViewModel>(context, listen: false);
      homeVM.loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Ruggine Online Chat"),
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, homeVM, child) {
          final users = homeVM.users;

          if (users.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                title: Text(user.name),
                subtitle: Text(user.surname),
                onTap: () {
                  // TODO: Navigate to ChatPage or perform action
                },
              );
            },
          );
        },
      ),
    );
  }
}