CREATE TABLE messages (
                          id INTEGER PRIMARY KEY AUTOINCREMENT,
                          id_chat INTEGER NOT NULL,
                          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                          text TEXT NOT NULL,
                          sender INTEGER NOT NULL,
                          FOREIGN KEY (id_chat) REFERENCES chats(id),
                          FOREIGN KEY (sender) REFERENCES users(id)
);