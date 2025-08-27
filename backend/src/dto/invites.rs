use serde::{Deserialize, Serialize};
use chrono::NaiveDateTime;

#[derive(Serialize)]
pub struct InviteWithChatName {
    pub id: Option<i32>,
    pub id_chat: Option<i32>,
    pub creator: Option<i32>,
    pub receiver: Option<i32>,
    pub pending: Option<bool>,
    pub created_at: Option<NaiveDateTime>,
    pub chat_name: String,
}


#[derive(Deserialize)]
pub struct CreateGroupInviteRequest {
    pub receiver_ids: Vec<i32>
}
