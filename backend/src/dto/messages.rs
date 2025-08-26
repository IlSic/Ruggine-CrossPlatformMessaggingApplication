
#[derive(serde::Serialize, serde::Deserialize, Debug, Clone)]
pub struct MessageWithUsername {
    pub id: Option<i32>,
    pub id_chat: Option<i32>,
    pub id_sender: Option<i32>,
    pub content: Option<String>,
    pub created_at: Option<chrono::NaiveDateTime>,
    pub username: String,
}