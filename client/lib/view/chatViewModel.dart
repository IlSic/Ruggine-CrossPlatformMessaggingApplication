import 'package:client/repository/chatRepository.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';

class ChatViewModel extends ChangeNotifier {
  final ChatRepository model;
  final Chat chat;

  // Constructor
  ChatViewModel(this.model, this.chat) {
    loadMessages(); // Load messages when starting the screen
    model.addListener(_onMessagesUpdated); //TODO per websocket
  }

  List<Message> _messages = [];
  List<Message> get messages => _messages;

  List<User> _invitableUsers = [];
  List<User> get invitableUsers => _invitableUsers;

  Future<void> loadInvitableUsers() async {
    await model.getInvitableUsers(chat.id);
    _invitableUsers = model.invitableUsers;
    notifyListeners();
  }

  Future<void> sendInvites(List<int> userIds) async {
    await model.createInvitations(chat.id, userIds);
  }

  Future<void> loadMessages() async {
    await model.loadMessagesForChat(chat.id);
    _messages = model.getMessagesForChat(chat.id);
    notifyListeners();
  }

  void _onMessagesUpdated() {
    final updatedMessages = model.getMessagesForChat(chat.id);
    if (updatedMessages.length != _messages.length) {
      _messages = updatedMessages;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    model.removeListener(_onMessagesUpdated);
    super.dispose();
  }
}

class ChatPage extends StatelessWidget {
  final Chat chat;

  const ChatPage({super.key, required this.chat});

  @override
  Widget build(BuildContext context) {
    final chatRepo = Provider.of<ChatRepository>(context, listen: false);
    final currentUserId = 1; // TODO: Per ora hardcodede
    final currentUsername = "daddarev"; //TODO hardoced

    return ChangeNotifierProvider(
      create: (_) => ChatViewModel(chatRepo, chat),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Ruggine Online Chat", style: TextStyle(fontSize: 18)),
              Text(
                chat.name ?? "Unnamed Chat",
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ],
          ),
          actions: [
            if (chat.type == 'group')
              Consumer<ChatViewModel>(
                builder: (context, vm, _) => IconButton(
                  icon: const Icon(Icons.person_add),
                  tooltip: "Invite users",
                  onPressed: () => _showInviteDialog(context, vm),
                ),
              ),
          ],
        ),
        body: Consumer<ChatViewModel>(
          builder: (context, viewModel, _) {
            final messages = viewModel.messages;

            return Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    // space from borders
                    child: ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[messages.length - 1 - index];
                        final isMine = msg.senderUsername == currentUsername;

                        return Align(
                          alignment: isMine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(12),
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.7,
                            ),
                            decoration: BoxDecoration(
                              color: isMine
                                  ? Colors.green[200]
                                  : Colors.grey[300],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: isMine
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  msg.senderUsername,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  msg.content,
                                  style: const TextStyle(fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _formatTime(msg.timestamp),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // Writing bar for new messages
                _MessageInput(chat: chat),
              ],
            );
          },
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

// Function to handle the invitation of new users in the chat group
void _showInviteDialog(BuildContext context, ChatViewModel vm) async {
  await vm.loadInvitableUsers();
  final users = vm.invitableUsers;

  final Set<int> selectedUserIds = {};

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Invite users"),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isSelected = selectedUserIds.contains(user.id);

                return CheckboxListTile(
                  title: Text("${user.name} ${user.surname}"),
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedUserIds.add(user.id);
                      } else {
                        selectedUserIds.remove(user.id);
                      }
                    });
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedUserIds.isNotEmpty) {
                  try {
                    await vm.sendInvites(selectedUserIds.toList());
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Invitations sent")),
                    );
                  } catch (e) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error sending invites: $e")),
                    );
                  }
                }
              },
              child: const Text("Invite"),
            ),
          ],
        ),
      );
    },
  );
}

class _MessageInput extends StatefulWidget {
  final Chat chat;

  const _MessageInput({required this.chat});

  @override
  State<_MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<_MessageInput> {
  final TextEditingController _controller = TextEditingController();

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final viewModel = Provider.of<ChatViewModel>(context, listen: false);
    final userId = 1; // TODO: prendi user dinamico

    // Simulazione invio al repository
    /*
    final newMessage = Message(
      id: DateTime.now().millisecondsSinceEpoch,
      chatId: widget.chat.id,
      createdAt: DateTime.now(),
      text: text,
      senderId: userId,
    );

    // Aggiorna direttamente (oppure chiama un metodo del repo/viewModel)
    viewModel.model.addMessage(widget.chat.id, newMessage);

     */

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _sendMessage,
              icon: const Icon(Icons.send),
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
  }
}
