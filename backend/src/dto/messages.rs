use actix::{Message, Recipient};
use serde::{Deserialize, Serialize};

#[derive(serde::Serialize, serde::Deserialize, Debug, Clone)]
pub struct MessageWithUsername {
    pub id: Option<i32>,
    pub id_chat: Option<i32>,
    pub id_sender: Option<i32>,
    pub content: Option<String>,
    pub created_at: Option<chrono::NaiveDateTime>,
    pub username: String,
}

#[derive(Message, Clone, Serialize)]
#[rtype(result = "()")]
pub struct ChatMessage {
    pub id_chat: i32,
    pub id_sender: i32,
    pub content: String,
    pub created_at: chrono::NaiveDateTime,
    pub username: String
}

#[derive(Message)]
#[rtype(result = "()")]
pub struct RegisterUser {
    pub user_id: i32,
    pub addr: Recipient<ChatMessage>
}


#[derive(Deserialize, Debug)]
pub struct IncomingMessage {
    pub chat_id: i32,
    pub text: String
}