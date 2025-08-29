use serde::{Deserialize, Serialize};

#[derive(Debug, Deserialize)]
pub struct LoginRequest {
    pub username: String,
    pub password: String
}

#[derive(Serialize)]
pub struct UserDTO {
    pub id: i32,
    pub username: String,
    pub name: String,
    pub surname: String,
    pub age: i32,
}