use chrono::NaiveDateTime;
use diesel::prelude::*;
use crate::schema::chats::creator;
use super::schema::{users, chats, messages, invites};
use serde::{Serialize, Deserialize};
use chrono::NaiveDateTime as Timestamp;


#[derive(Insertable, Queryable, Selectable, Deserialize)]
#[diesel(table_name = users)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct NewUser {
    pub username: String,
    pub name: String,
    pub surname: String,
    pub password: String,
}

#[derive(Insertable, Queryable, Selectable, Deserialize)]
#[diesel(table_name = chats)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct NewChat {
    pub name: String,
    pub creator: Option<i32>,
    pub chat_type: String,
}

#[derive(Insertable, Queryable, Selectable, Deserialize)]
#[diesel(table_name = messages)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct NewMessage {
    pub id_chat: Option<i32>,
    pub text: String,
    pub sender: Option<i32>,
}
#[derive(Insertable, Queryable, Selectable)]
#[diesel(table_name = invites)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct NewInvite {
    pub id_chat: Option<i32>,
    pub creator: Option<i32>,
    pub receiver: Option<i32>,
}


#[derive(Queryable, Insertable, Selectable, Debug, Serialize)]
#[diesel(table_name = chats)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Chat {
    pub id: Option<i32>,
    pub name: String,
    pub creator: Option<i32>,
    pub chat_type: String,
    pub created_at: Option<NaiveDateTime>,
}

#[derive(Queryable, Selectable, Debug, Serialize)]
#[diesel(table_name = invites)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Invite {
    pub id: Option<i32>,
    pub id_chat: Option<i32>,
    pub creator: Option<i32>,
    pub receiver: Option<i32>,
    pub pending: Option<bool>,
    pub created_at: Option<NaiveDateTime>,
}

#[derive(Queryable, Insertable, Selectable, Debug, Clone, PartialEq, Eq, Hash, Serialize)]
#[diesel(table_name = messages)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct Message {
    pub id: Option<i32>,
    pub id_chat: Option<i32>,
    pub created_at: Option<NaiveDateTime>,
    pub text: String,
    pub sender: Option<i32>,
}
#[derive(Debug, Queryable, Insertable, Selectable, Serialize)]
#[diesel(table_name = users)]
#[diesel(check_for_backend(diesel::sqlite::Sqlite))]
pub struct User {
    pub id: Option<i32>,
    pub username: String,
    pub name: String,
    pub surname: String,
    pub password: String,
    pub salt: Vec<u8>,
    pub hash: Vec<u8>, 
    pub age: Option<i32>,
}





