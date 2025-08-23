## Login Screen ##

- POST /login
(Con dati dell'accesso)
Dipende molto da come volete gestire l'autenticazione lato backend, non so se esiste un tool per i cookie di sessione (middleware) come in AW1.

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
      "created_at": "2025-08-22T08:41:29"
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
      "created_at": "2025-08-22T20:15:01"
    },
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

## Chat creation screen ##

URL:  `/api/users`

HTTP Method: GET

Description: Retrieve all the users of the database

Response: 
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "user_id": 1,
      "name": "Carlo",
      "surname": "Cazzon"
      "Metti gli altri dettagli sull'utente qui"
    },
  ]
  ``` 
- `503 Impossible to retrieve open assignments` - Server error

### 🔸 __Create a new chat__

URL: `/api/chats/new`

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

  ```json
  {
    "chatId": 10,
    "chat endpoint oppure basta l'id????"
  }
  ```
- `422 Users incompatibility` : Error in validating user's group

  ```json
  {
    "error": "Users incompatibility",
    "details": "Aggiungi qui eventuale dettaglio di validazione per gli utenti, se previsto un controllo lato backend"
  }
  ```

- `400 Generic validation errors` - Inserisci tipo di errore possibile
- `503 Unable to create new chat` - DB or server error

## Schermata Chat specifica ##

### 🔸 __Get past messages of the chat__

URL:  `/api/chats/{chat_id}/messages`

HTTP Method: GET

CONTROLLARE SE METTERE UN ALTRO PARAMETRO NEL PATH PER AGGIUNGERE LA QUANTITà DI MESSAGGI DA RICEVERE
Description: Retrieve x messages for the chat identified by `chat_id`

Response: 
- `200 Ok` - returns the JSON object:

  ```json
  [
    {
      "Qui scrivi tu in base al db e funzioni dao cosa mi mandi"
      "Indicativamente mi serve lista ordinata di messaggi per data con nome di chi ha mandato"
    },
  ]
  ``` 
- `503 Impossibl

### 🔸 __Send an invitation for an existing group chat__

URL: `/api/invites/{chat_id}/new`

HTTP Method: POST.

Description: Create a new invitation for a user to join the group chat identified by `chat_id`

Request body:
```json
{
  "chat_id": "",
  "sender_user": "Pippo Baudo (pace all'anima sua)",
  "user": "Pippo Franco",
  "timestamp": "11/09/2025",
  "Campo message aggiuntivo per messaggio di invito?"
}
```
Response: 

- `201 Created`: Return of the new chat id in json format

  ```json
  {
    "invitation_id": 10,
  }
  ```

- `400 Generic validation errors` - Cannot create the invitation
- `503 Unable to create new chat` - DB or server errore to retrieve invitations` - Server error

## EndPoints ##

Da fare quando avremo creato gli endpoint con websocket.

ENDPOINT della webSocket data la chat ID
Per mandare messaggi (Sostituisce il /message)

- Endpoint per la chat privata:

"example/endpoint/chat_id"

- Endpoint chat di gruppo

"example/endpoint/chat_id"




