use serde::Deserialize;

#[derive(Deserialize)]
pub struct CreateChatRequest {
    pub name: String,
    pub is_group: bool,
    pub user_ids: Vec<i32>
}
