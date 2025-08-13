CREATE TABLE users (
                       id INTEGER PRIMARY KEY AUTOINCREMENT,
                       username TEXT NOT NULL UNIQUE,
                       name TEXT NOT NULL,
                       surname TEXT NOT NULL,
                       age INTEGER
);