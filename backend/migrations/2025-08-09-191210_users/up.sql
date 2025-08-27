CREATE TABLE users (
                       id INTEGER PRIMARY KEY AUTOINCREMENT,
                       username TEXT NOT NULL UNIQUE,
                       name TEXT NOT NULL,
                       surname TEXT NOT NULL,
                       password TEXT NOT NULL,
                       hash BLOB NOT NULL,
                       salt BLOB NOT NULL,
                       age INTEGER
);
