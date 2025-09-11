// Ruggine by G60

// REPOSITORY CLASSES:
// **************************************************************************
// Class for message
class Message {
  final int id;
  final int chatId;
  final String senderUsername;
  final int senderId;
  final String content;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.chatId,
    required this.senderUsername,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id']  ?? -1,
      chatId: json['id_chat'],
      senderId: json['id_sender'],
      senderUsername: json['username'],
      timestamp: DateTime.parse(json['created_at']),
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_chat': chatId,
    'id_sender': senderId,
    'username': senderUsername,
    'created_at': timestamp,
    'content': content,
  };
}

// **************************************************************************
// Class for user
class User {
  final int id;
  final String username;
  final String name;
  final String surname;
  final int age;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.surname,
    required this.age,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      name: json['name'],
      surname: json['surname'],
      age: json['age'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'username': username,
    'name': name,
    'surname': surname,
    'age': age,
  };
}

// **************************************************************************
// Class for chat (could be private or a group chat)
class Chat {
  final int id;
  String name;
  final int creator;
  final String type;
  final DateTime creationDate;
  final Message? lastMessage;

  Chat({
    required this.id,
    required this.name,
    required this.creator,
    required this.type,
    required this.creationDate,
    required this.lastMessage
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      name: json['name'],
      creator: json['creator'],
      type: json['chat_type'],
      creationDate: DateTime.parse(json['created_at']),
      lastMessage: json['last_message'] != null ? Message.fromJson(json['last_message'])
          : null, // If there is no last message, we put Null
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'creator': creator,
    'chat_type': type,
    'created_at': creationDate.toIso8601String(),
  };
}

// **************************************************************************
// Class for invitation
class Invitation {
  final int id;
  final int chatId;
  final int creatorId;
  final int receiverId;
  final String chatName;
  final DateTime timestamp;

  Invitation({
    required this.id,
    required this.chatId,
    required this.creatorId,
    required this.receiverId,
    required this.chatName,
    required this.timestamp,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) {
    return Invitation(
      id: json['id'],
      chatId: json['id_chat'],
      creatorId: json['creator'],
      receiverId: json['receiver'],
      chatName: json['chat_name'],
      timestamp: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_chat': chatId,
    'creator': creatorId,
    'receiver': receiverId,
    'chat_name': chatName,
    'created_at': timestamp.toIso8601String(),
  };
}
// ************************************************************************


