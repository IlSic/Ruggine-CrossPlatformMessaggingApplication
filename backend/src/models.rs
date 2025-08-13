use diesel::prelude::*;
use super::schema::{users, chats, messages, invites};
use chrono::NaiveDateTime as Timestamp;

#[derive(Insertable)]
#[diesel(table_name = users)]
pub struct NewUser<'a> {
    pub username: &'a str,
    pub name: &'a str,
    pub surname: &'a str,
}

#[derive(Insertable)]
#[diesel(table_name = chats)]
pub struct NewChat<'a> {
    pub name: &'a str,
    pub chat_type: &'a str,
}

#[derive(Insertable)]
#[diesel(table_name = messages)]
pub struct NewMessage<'a> {
    pub id_chat: &'a i32,
    pub text: &'a str,
    pub sender: &'a i32,
}
#[derive(Insertable)]
#[diesel(table_name = invites)]
pub struct NewInvite<'a> {
    pub id_chat: &'a i32,
    pub creator: &'a i32,
    pub receiver: &'a i32,
}
#[derive(Queryable)]
#[diesel(table_name = users)]
pub struct User {
    pub id: i32,
    pub username: String,
    pub name: String,
    pub surname: String,
    pub age: Option<i32>,
}

#[derive(Queryable)]
#[diesel(table_name = chats)]
pub struct Chat {
    pub id: i32,
    pub name: Option<String>,
    pub chat_type: String,
    pub created_at: Timestamp,
}

#[derive(Queryable)]
#[diesel(table_name = messages)]
pub struct Message {
    pub id: i32,
    pub id_chat: i32,
    pub created_at: Timestamp,
    pub text: String,
    pub sender: i32,
}

#[derive(Queryable)]
#[diesel(table_name = invites)]
pub struct Invite {
    pub id: i32,
    pub id_chat: i32,
    pub creator: i32,
    pub receiver: i32,
    pub created_at: Timestamp,
}
