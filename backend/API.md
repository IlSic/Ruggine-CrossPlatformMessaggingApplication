## Login Screen ##

### 🔸 __Login__
URL `/api/auth/login`

HTTP Method: POST

Description: Create a session (login)

Request body:
```json
{
  "username": "daverberi",
  "password": "sidonnacurami"
}
```
Response:

- `200 Ok` - login successful
- `400 Bad Request` - login failed, user already authenticated
- `401 Unauthorized` - login failed, invalid credentials


### 🔸 __Get user's info__

URL:  `/api/auth/me`

HTTP Method: GET

Description: Retrieve all the information about the logged user

Response:
- `200 Ok` - returns the JSON object:

  ```json
  {
    "id": 1,
    "username": "daverberi",
    "name": "Davide",
    "surname": "Reverberi",
    "age": 23
  }  
  ```
- `401 Unauthorized` - login failed, invalid credentials


## Home Screen ##

### 🔸 __Get user's chats__

URL:  `/api/chats`

HTTP Method: GET

Description: Retrieve all the chats of the logged user

Response: 
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "id": 1,
      "name": "Daje Roma Dajer",
      "creator": 1,
      "chat_type": "group",
      "created_at": "2025-08-22T08:41:29",
      "last_message": "Oggetto messaggio con nome del mittente, contenuto e timestamp"
    },
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

### 🔸 __Get user's pending invites__

URL:  `/api/invites`

HTTP Method: GET

Description: Retrieve all the pending invites received by the logged user

Response: 
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "id": 4,
      "id_chat": 3,
      "creator": 2,
      "receiver": 1,
      "pending": true,
      "created_at": "2025-08-22T20:15:01",
      "chat_name":  "chat3",
    },
  ...
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

### 🔸 __Accept an invitation__

URL:  `/api/invites/{invite_id}`

HTTP Method: PATCH

Description: Accept the invite identified by `invite_id`

Response: 

- `204 No Content` - success
- `404 Not Found` - wrong id

### 🔸 __Decline an invitation__

URL:  `/api/invites/{invite_id}`

HTTP Method: DELETE  

Description: Decline and delete the invite identified by `invite_id`

Response:

- `204 No Content` - success
- `404 Not Found` - wrong id

## Chat creation screen ##

### 🔸 __Get all the users__

URL:  `/api/users`

HTTP Method: GET

Description: Retrieve all the users of the database

Response: 
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "id": 1,
      "username": "daddarev",
      "name": "Davide",
      "surname": "Reverberi",
      "password": "sidonnacurami",
      "age": 23
    },
    ...
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

### 🔸 __Create a new chat__

URL: `/api/chats`

HTTP Method: POST.

Description: Add a new chat to the database, specifying the users of the chat and the features of the chat. It returns the newwly created chat, if there are no violations.

**NOTE:** If the is_group is 0, then the name field will be "null". This means that we have a private chat and the name of the chat will be provided by the backend by using ids.

Request body:
```json
{
  "name": "Daje Roma Dajer",
  "is_group": 1,
  "user_ids": [3, 7, 12, 15],
}
```
Response: 

- `201 Created`: Return of the new chat id in json format
- `422 Users incompatibility` : Error in validating user's group
- `400 Generic validation errors` - Inserisci tipo di errore possibile
- `503 Unable to create new chat` - DB or server error

## Schermata Chat specifica ##

### 🔸 __Get past messages of the chat__

URL:  `/api/chats/{chat_id}/messages/{num_messages}`

HTTP Method: GET

Description: Retrieve the last `num_messages` messages for the chat identified by `chat_id`

Response: 

**NOTE:** The anwser body is a list of messagges ordered by the timestamp

- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "id":3,
      "id_chat":3,
      "id_sender": 2,
      "content":"Ciao",
      "created_at":"2025-08-23T13:37:32",
      "username":"ilsic"
    },
    {
      "id":4,
      "id_chat":3,
      "id_sender": 1,
      "content":"Ciao a te!",
      "created_at":"2025-08-23T13:37:32",
      "username":"daddarev"
    },
    ...
  ]
  ``` 
- `500 Internal Server Error` - DB error

### 🔸 Get valid users that can be invited to the group chat__

URL: `/api/chats/{chat_id}/users_to_invite`

HTTP Method: GET.

Description: Retrieve all the users without any invitation for the chat identified by `chat_id`

Response:
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "id": 1,
      "username": "daddarev",
      "name": "Davide",
      "surname": "Reverberi",
      "age": 23
    },
    ...
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

### 🔸 __Send an invitation for an existing group chat__

URL: `/api/chats/{chat_id}/invites`

HTTP Method: POST.

Description: Create a new invitation for a user to join the group chat identified by `chat_id`

Request body:
```json
{
  "receiver_ids": [2, 3, 4]
}
```
Response: 

- `201 Created`: Success
- `404 Not Found` - Wrong chat_id
- `503 Unable to create new chat` - DB or server errore to retrieve invitations` - Server error

## EndPoints ##

### 🔸 __Open WebSocket connection to chat__

URL: `/ws`

Protocol: WebSocket (`ws://` or `wss://`), url finale (`ws://127.0.0.1:8080/ws`)

Description: Opens a persistent WebSocket connection with the server.  
This is used for real-time chat message exchange (sending and receiving messages in real time).  
Authentication is handled via session cookie, and the user must be logged in.

Request headers:
- `Cookie: id=<session-cookie>` – same as the cookie returned during login

Message format (JSON) Client -> Server:
```json
{
  "chat_id": 1,
  "text": "Ciao a tutti!"
}
```

Message format (JSON) Server -> Client:
```json
{
  "id_chat": 1,
  "id_sender": 1,
  "content": "Ciao a tutti!",
  "created_at":"2025-09-09T11:08:10.258110400",
  "username":"daverberi"
}
```



