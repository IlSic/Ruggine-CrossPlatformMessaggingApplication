use serde::Deserialize;

#[derive(Deserialize)]
pub struct CreateChatRequest {
    pub name: String,
    pub is_group: i32,
    pub user_ids: Vec<i32>
}
