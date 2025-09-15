//Ruggine by G60

import 'package:client/repository/chatRepository.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';

class NewChatViewModel extends ChangeNotifier {
  final ChatRepository _repo;

  List<User> _allUsers = []; // get all users
  List<User> get allUsers => _allUsers;

  final Set<int> _selectedUserIds = {}; // users id
  Set<int> get selectedUserIds => _selectedUserIds;

  String _groupName = '';  // name of the new group
  String get groupName => _groupName;

  // Authenticated user
  late final int _loggedUserId;
  int get loggedUserId => _loggedUserId;

  NewChatViewModel(this._repo) {
    _loggedUserId = _repo.loggedUserId!; // it can be null
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    await _repo.loadUsers();

    // We need to remove the user whose id is the authenticated one
    // (User cannot invite himself to join a group)
    _allUsers = _repo.users.where((user) => user.id != _loggedUserId).toList();

    notifyListeners();
  }

  void toggleUserSelection(int userId) {
    if (_selectedUserIds.contains(userId)) {
      _selectedUserIds.remove(userId);
    } else {
      _selectedUserIds.add(userId);
    }
    notifyListeners();
  }

  void updateGroupName(String name) {
    _groupName = name;
    notifyListeners();
  }

  Future<void> createChat() async {
    if (_selectedUserIds.isEmpty) return;

    if (_selectedUserIds.length == 1) {
      await _repo.createChat("null", _selectedUserIds.toList(), false);  // Chat is private
    } else if (_selectedUserIds.length >= 2) {
      if (_groupName.trim().isEmpty) {
        throw Exception("Group name cannot be empty");
      }
      await _repo.createChat(_groupName.trim(), _selectedUserIds.toList(), true);
    }
    _selectedUserIds.clear();
    _groupName = '';
    notifyListeners();
  }
}

class NewChatPage extends StatelessWidget {
  const NewChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text("Ruggine online chat"),
      ),
      body: Consumer<NewChatViewModel>(
        builder: (context, vm, child) {
          if (vm.allUsers.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "Select chat members",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vm.allUsers.length,
                          itemBuilder: (context, index) {
                            final user = vm.allUsers[index];
                            final isSelected = vm.selectedUserIds.contains(user.id);

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: isSelected ? Colors.green : Colors.grey.shade300,
                                  width: isSelected ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.shade100,
                                    blurRadius: 3,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: CheckboxListTile(
                                title: Text("${user.name} ${user.surname}"),
                                value: isSelected,
                                onChanged: (_) => vm.toggleUserSelection(user.id),
                                controlAffinity: ListTileControlAffinity.leading,
                              ),
                            );
                          },
                        ),
                      ),

                      // Field to enter the name of the group chat
                      if (vm.selectedUserIds.length >= 2) ...[
                        const SizedBox(height: 24),
                        TextField(
                          onChanged: vm.updateGroupName,
                          decoration: InputDecoration(
                            labelText: "Group Name",
                            border: OutlineInputBorder(),
                            errorText: vm.groupName.trim().isEmpty ? "Required" : null,
                          ),
                        ),
                      ],

                      // Button to create the new chat
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {  // We need to check if the user entered the name of the group chat, if it's a group chat
                            if (vm.selectedUserIds.length >= 2 && vm.groupName.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Group name cannot be empty")),
                              );
                              return;
                            }
                            try {
                              await vm.createChat();
                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: const Text("Failed to Create Chat"),
                                      content: const Text("It was not possible to create the chat. Please try again."),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(context).pop(),
                                          child: const Text("OK"),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            "Create",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
