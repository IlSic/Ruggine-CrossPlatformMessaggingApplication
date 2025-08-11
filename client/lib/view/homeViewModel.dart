import 'package:client/repository/chatRepository.dart';
import 'package:client/view/chatViewModel.dart';
import 'package:client/view/newChatViewModel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';

class HomeViewModel extends ChangeNotifier {
  final ChatRepository _repo;

  List<Chat> _chats = []; // getting all the chats from the repo
  List<Chat> get chats => _chats;

  HomeViewModel(this._repo);

  Future<void> loadChats(String userId) async {
    await _repo.loadChatsForUser(userId);
    _chats = _repo.chats;
    notifyListeners();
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
      homeVM.loadChats("1"); // <-- change the hardcoded ID TODO
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme
            .of(context)
            .colorScheme
            .inversePrimary,
        title: const Text("Ruggine Online Chat"),
      ),
      body: Consumer<HomeViewModel>(
        builder: (context, homeVM, child) {
          final chats = homeVM.chats;

          if (chats.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(  //Scrollable list of chats
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // Title
                      const Text(
                        "All open chats:",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),

                      const SizedBox(height: 24),

                      // Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final chatRepo = Provider.of<ChatRepository>(context, listen: false);
                            // Navigation to the page to create new chats
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => NewChatViewModel(chatRepo),
                                  child: const NewChatPage(),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green, // <-- Bottone verde
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text(
                            "New Chat",
                            style: TextStyle(fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),

                      // List of chats
                      const SizedBox(height: 16),
                      ListView.builder(
                        shrinkWrap: true,
                        //To avoid problems
                        physics: const NeverScrollableScrollPhysics(),
                        // Parent is the scroll handler
                        itemCount: chats.length,
                        itemBuilder: (context, index) {
                          final chat = chats[index];

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade200,
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Colors.blueGrey,
                                child: Icon(
                                  Icons.chat_bubble_outline,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(chat.name ?? "Unnamed Chat"),
                              //subtitle: Text("ID: ${chat.id}"), //Fix this
                              onTap: () {
                                // TODO: Navigate to ChatPage or perform action
                              },
                            ),
                          );
                        },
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
