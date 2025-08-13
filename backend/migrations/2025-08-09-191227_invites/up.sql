CREATE TABLE invites (
                         id INTEGER PRIMARY KEY AUTOINCREMENT,
                         id_chat INTEGER NOT NULL,
                         creator INTEGER NOT NULL,
                         receiver INTEGER NOT NULL,
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                         FOREIGN KEY (id_chat) REFERENCES chats(id),
                         FOREIGN KEY (creator) REFERENCES users(id)
);