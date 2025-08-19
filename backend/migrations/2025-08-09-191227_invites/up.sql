CREATE TABLE invites (
                         id INTEGER PRIMARY KEY AUTOINCREMENT,
                         id_chat INTEGER,
                         creator INTEGER,
                         receiver INTEGER,
                         pending BOOLEAN DEFAULT 1,  -- invitation is pending by default
                         created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                         FOREIGN KEY (id_chat) REFERENCES chats(id),
                         FOREIGN KEY (creator) REFERENCES users(id),
                         FOREIGN KEY (receiver) REFERENCES users(id)

);