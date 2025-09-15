use diesel::{RunQueryDsl, SqliteConnection};
use crate::models::*;
use diesel::prelude::*;
use log::{error, info, warn};
use crate::dto::chats::ChatWithMessage;
use crate::models::{Chat, NewInvite, User};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name, get_chats_for_user};
use crate::ops::invite_operations::{accept_invite, create_invite};
use crate::ops::message_operations::{get_last_message};
use crate::schema::users;



pub fn get_last_messages(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<ChatWithMessage>>{
    let chats = get_chats_for_user(conn, user_id)?;

    chats
        .into_iter()
        .map(|chat| {
            let last_message = match get_last_message(conn, chat.id.unwrap()) {
                Ok(message) => Some(message),
                Err(_) => None
            };

            Ok(ChatWithMessage {
                id: chat.id.unwrap(),
                name: chat.name,
                creator: chat.creator.unwrap(),
                chat_type: chat.chat_type,
                created_at: chat.created_at.unwrap(),
                last_message,
            })
        }).collect::<QueryResult<Vec<ChatWithMessage>>>()
}

pub fn get_all_users(conn: &mut SqliteConnection) -> QueryResult<Vec<User>> {
    users::table.load(conn)
}

pub fn push_user(conn: &mut SqliteConnection, user: NewUser) -> QueryResult<usize> {
    diesel::insert_into(users::table)
        .values(&user)
        .execute(conn)
}
pub fn initiate_group_chat(conn: &mut SqliteConnection, host: User, first_members: Vec<User>, title: String ) -> QueryResult<Chat> {
    let ret = match create_group_chat(conn, host.id.unwrap(), title.clone()){
        Ok(ret) => ret,
        Err(e) => {
            error!("Failed to create group chat, error: {:?}", e);
            return Err(e)
        }
    };
    info!("{:?}", ret);
    let chat = match get_chat_by_name(conn, title.clone()){
        Ok(chat) => chat,
        Err(e) => {
            error!("Failed to fetch chat, error: {:?}", e);
            return Err(e) }
    };
    let id_chat = chat.id;

    for member in first_members {
        let invite = match create_invite(conn,NewInvite{
            id_chat,
            creator: host.id,
            receiver: member.id,
        }){
            Ok(invite) => invite,
            Err(e) => {
                error!("Failed to send out an invite, error: {:?}", e);
                return Err(e)
            }
        };
    }
    get_chat_by_name(conn, title)
}
pub fn compose_username_pair(user1: &User, user2: &User) -> String {
    if user1.id < user2.id {
        format!("{} - {}", user1.username, user2.username)
    } else {
        format!("{} - {}", user2.username, user1.username)
    }
}

pub fn initiate_private_chat(conn: &mut SqliteConnection, from: User, to: User ) -> QueryResult<Chat> {
    let name = compose_username_pair(&from, &to);

    let ret = match create_private_chat(conn, name.clone(), from.id.unwrap()){
        Ok(ret) => ret,
        Err(e) => {
            error!("Failed to create private chat, error: {:?}", e);
            return Err(e)
        }
    };

    info!("Created private chat, rows written: {}", ret);
    let chat = match get_chat_by_name(conn, name.clone()){
        Ok(chat) => chat,
        Err(e) => {
            error!("Failed to fetch chat, error: {:?}", e);
            return Err(e) }
    };
    let invite = match create_invite(conn, NewInvite{
        id_chat: chat.id,
        creator: from.id,
        receiver: to.id,
    }){
        Ok(invite) => invite,
        Err(e) => {
            error!("Failed to send out an invite, error: {:?}", e);
            return Err(e)
        }
    };
    match accept_invite(conn, invite){
        Ok(invite) => invite,
        Err(e) => {
            error!("Failed to accept the invite, error: {:?}", e);
            return Err(e)
        }
    };
    get_chat_by_name(conn, name)
}

pub fn get_user_by_username(conn: &mut SqliteConnection, uname: String) -> QueryResult<User> {
    users::table
        .filter(users::username.eq(uname))
        .first(conn)
}

pub fn get_user_by_id(conn: &mut SqliteConnection, id: i32) -> QueryResult<User> {
    users::table
        .filter(users::id.eq(id))
        .first(conn)
}
