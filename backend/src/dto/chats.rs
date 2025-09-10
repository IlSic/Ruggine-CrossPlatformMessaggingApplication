use serde::{Deserialize, Serialize};
use crate::dto::messages::MessageWithUsername;

#[derive(Deserialize)]
pub struct CreateChatRequest {
    pub name: String,
    pub is_group: i32,
    pub user_ids: Vec<i32>
}

#[derive(Serialize)]
pub struct ChatWithMessage {
    pub id: i32,
    pub name: String,
    pub creator: i32,
    pub chat_type: String,
    pub created_at: chrono::NaiveDateTime,
    pub last_message: Option<MessageWithUsername>
}
