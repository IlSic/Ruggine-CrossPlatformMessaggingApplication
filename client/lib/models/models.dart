// Ruggine by G60

// REPOSITORY CLASSES:
// **************************************************************************
// Class for message
class Message {
  final String id;
  final String chatId;
  final String senderId;
  final DateTime timestamp;
  final String content;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.timestamp,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      chatId: json['chat_id'],
      senderId: json['sender_id'],
      timestamp: DateTime.parse(json['timestamp']),
      content: json['content'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'chat_id': chatId,
    'senderId': senderId,
    'timestamp': timestamp,
    'content': content,
  };
}

// **************************************************************************
// Class for user
class User {
  final String id;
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
  final String name;
  final int creator;
  final String type;
  final DateTime creationDate;

  Chat({
    required this.id,
    required this.name,
    required this.creator,
    required this.type,
    required this.creationDate,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      name: json['name'],
      creator: json['creator'],
      type: json['chat_type'],
      creationDate: DateTime.parse(json['created_at']),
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
  final DateTime timestamp;

  Invitation({
    required this.id,
    required this.chatId,
    required this.creatorId,
    required this.timestamp,
  });

  factory Invitation.fromJson(Map<String, dynamic> json) {
    return Invitation(
      id: json['id'],
      chatId: json['id_chat'],
      creatorId: json['creator'],
      timestamp: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'id_chat': chatId,
    'creator': creatorId,
    'created_at': timestamp.toIso8601String(),
  };
}


// ************************************************************************


