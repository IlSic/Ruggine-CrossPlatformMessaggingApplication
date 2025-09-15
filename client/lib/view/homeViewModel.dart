// Ruggine by G60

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

  List<Invitation> _invitations = [];
  List<Invitation> get invitations => _invitations;

  // Map to handle all the last messages of the chats, given chat ids
  Map<int, Message> _lastMessages = {};

  // Callback to get the last message of the chat, given chatId
  Message? getLastMessageForChat(int chatId) => _lastMessages[chatId];

  // To handle the unread messages in the home page
  final Set<int> _unreadChats = {};
  bool hasUnreadMessage(int chatId) => _unreadChats.contains(chatId);

  HomeViewModel(this._repo) {
    _repo.addListener(_onRepoUpdated);
  }

  // Load user's invitations and chats with last message received
  // Connect to the global websocket of the application
  Future<void> loadHomePage() async {

    await _repo.loadLoggedUserData(); // load user data to update ChatRepository

    await _repo.loadInvitationsForUser(); // load invitations
    _invitations = List<Invitation>.from(_repo.invitations);

    await _repo.loadChatsForUser(); // load chats
    _chats = List<Chat>.from(_repo.chats);
    _lastMessages.clear();

    // For each of the chats, load the last message and save it in _lastMessages data structure
    for (var chat in _chats) {
      if (chat.lastMessage != null) {
        _lastMessages[chat.id] = chat.lastMessage!;
        //_lastMessages.putIfAbsent(chat.id, () => chat.lastMessage!);
      }
    }
    await _repo.connectToAllChats(); // Connect to the global websocket of each chat to get new updates (messages)
    notifyListeners();
  }

  // Logic to send to notify the server that the invitation is accepted
  // We render the GUI before getting the answer back from the server --> reactive GUI but lack of security
  Future<void> acceptInvitation(Invitation invitation) async {
    await _repo.acceptInvitation(invitation.id);
    _invitations.removeWhere((inv) => inv.id == invitation.id);

    // Load again the screen with the updated chats and invitations
    await loadHomePage();
    notifyListeners();
  }

  // Logic to send to notify the server that the invitation is refused
  // Again, we render the GUI before getting the answer back from the server --> reactive GUI but lack of security
  Future<void> declineInvitation(Invitation invitation) async {
    await _repo.declineInvitation(invitation.id);
    _invitations.removeWhere((inv) => inv.id == invitation.id);
    notifyListeners();
  }

  // Callback definition for the update of the chats with the last message
  // This callback is launched when a new message arrives and the user is in the home page
  void _onRepoUpdated() {

    // Update last messages every time something is received
    for (var chat in _chats) {
      final messages = _repo.getMessagesForChat(chat.id);
      if (messages.isNotEmpty) {
        final last = messages.last;
        final currentLast = _lastMessages[chat.id];

        // If the logged user sent the message, then we don't have to show it as "unread"
        if (_repo.loggedUsername == last.senderUsername) continue;

        // If a new message arrives, save it as "unread"
        if (currentLast == null || last.id != currentLast.id) {
          _lastMessages[chat.id] = last;
          _unreadChats.add(chat.id);
        }
      }
    }
    notifyListeners();
  }

  // Function to mark as read a chat --> Updates the UI
  void markChatAsRead(int chatId) {
    _unreadChats.remove(chatId);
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
      homeVM.loadHomePage();
    });
  }

  // Function to format the time
  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    if (now.difference(dateTime).inDays == 0) {
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } else {
      return "${dateTime.day}/${dateTime.month}";
    }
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
          final chats = homeVM.chats;

          return Align(
            alignment: Alignment.topCenter,
            child: SingleChildScrollView(
              //Scrollable list of chats
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Invitations:",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Show invitations (if existent)
                      if (homeVM.invitations.isNotEmpty)
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: homeVM.invitations.length,
                          itemBuilder: (context, index) {
                            final invitation = homeVM.invitations[index];
                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.yellow[50],
                                border: Border.all(color: Colors.orangeAccent),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.mail_outline,
                                  color: Colors.orange,
                                ),
                                title: Text(
                                  invitation.chatName.toString() ??
                                      "Unnamed Chat",
                                ),
                                subtitle: const Text(
                                  "You’ve been invited to join this chat.",
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.check,
                                        color: Colors.green,
                                      ),
                                      onPressed: () {
                                        homeVM.acceptInvitation(invitation);
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        homeVM.declineInvitation(invitation);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      else // If there are no invitations
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            "No invitations at the moment",
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),

                      // Title
                      const Text(
                        "All open chats:",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            final chatRepo = Provider.of<ChatRepository>(
                              context,
                              listen: false,
                            );
                            // Navigation to the page to create new chats
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => NewChatViewModel(chatRepo),
                                  child: const NewChatPage(),
                                ),
                              ),
                            ).then((_) {
                              context.read<HomeViewModel>().loadHomePage();
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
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
                      if (chats.isNotEmpty)
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: chats.length,
                          itemBuilder: (context, index) {
                            final chat = chats[index];
                            final lastMessage = homeVM.getLastMessageForChat(chat.id);
                            final hasNewMessage = lastMessage != null;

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
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blueGrey,
                                  child: chat.type == 'group'
                                      ? const Icon(
                                          Icons.group,
                                          color: Colors.white,
                                        )
                                      : const Icon(
                                          Icons.chat_bubble_outline,
                                          color: Colors.white,
                                        ),
                                ),
                                title: Text(chat.name ?? "Unnamed Chat"),
                                subtitle: lastMessage != null
                                    ? Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${lastMessage.senderUsername}: ${lastMessage.content}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _formatTime(lastMessage.timestamp),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                )
                                    : const Text("No messages yet."),
                                trailing: homeVM.hasUnreadMessage(chat.id)
                                    ? Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.notifications_active,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                )
                                    : null,
                                onTap: () {
                                  final chatRepo = Provider.of<ChatRepository>(
                                    context,
                                    listen: false,
                                  );
                                  homeVM.markChatAsRead(chat.id);  // Clean the unread messages
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChangeNotifierProvider(
                                        create: (_) =>
                                            ChatViewModel(chatRepo, chat),
                                        child: ChatPage(chat: chat),
                                      ),
                                    ),
                                  ).then((_) {  // Force the reload of the user data when going back to home page from a different screen
                                    context.read<HomeViewModel>().loadHomePage();
                                  });
                                },
                              ),
                            );
                          },
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            "No open chats at the moment.",
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: FontStyle.italic,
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
