CREATE TABLE chats (
                       id INTEGER PRIMARY KEY AUTOINCREMENT,
                       name TEXT NOT NULL UNIQUE,
                       chat_type TEXT NOT NULL CHECK(chat_type IN ('private', 'group')),
                       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);