
import 'package:client/repository/chatRepository.dart';
import 'package:client/view/chatViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';

class NewChatViewModel extends ChangeNotifier {
  final ChatRepository _repo;

  List<User> _allUsers = []; // get all users
  List<User> get allUsers => _allUsers;

  final Set<String> _selectedUserIds = {}; // users id
  Set<String> get selectedUserIds => _selectedUserIds;

  NewChatViewModel(this._repo) {
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    await _repo.loadUsers();
    _allUsers = _repo.users;
    notifyListeners();
  }

  void toggleUserSelection(String userId) {
    if (_selectedUserIds.contains(userId)) {
      _selectedUserIds.remove(userId);
    } else {
      _selectedUserIds.add(userId);
    }
    notifyListeners();
  }

  Future<void> createChat() async {
    if (_selectedUserIds.isEmpty) return;

    /* TODO
    if (_selectedUserIds.length == 1) {
      await _repo.createOneToOneChat(_selectedUserIds.first);
    } else {
      await _repo.createGroupChat(_selectedUserIds.toList());
    }
     */
    await _repo.createChat(_selectedUserIds.toList());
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
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await vm.createChat();
                            if (context.mounted) {
                              Navigator.pop(context);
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
