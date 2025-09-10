use diesel::{RunQueryDsl, SqliteConnection};
use crate::schema::*;
use crate::models::*;

use diesel::prelude::*;
use crate::dto::chats::ChatWithMessage;
use crate::dto::messages::MessageWithUsername;
use crate::models::{Chat, NewInvite, NewChat, Invite, User};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name, get_chats_for_user};
use crate::ops::invite_operations::{accept_invite, create_invite};
use crate::ops::message_operations::{get_last_message, get_last_x_messages};
use crate::schema::messages::dsl::messages;
use crate::schema::users;



pub fn get_last_messages(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<ChatWithMessage>>{
    let chats = get_chats_for_user(conn, user_id)?;

    chats
        .into_iter()
        .map(|chat| {
            // Recupera opzionalmente l’ultimo messaggio per la chat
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
    let ret = create_group_chat(conn, host.id.unwrap(), title.clone())?;
    println!("{:?}", ret);
    let chat = get_chat_by_name(conn, title.clone());
    let id_chat = chat?.id;

    for member in first_members {
        let invite = create_invite(conn,NewInvite{
            id_chat,
            creator: host.id,
            receiver: member.id,
        });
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
    //nomino la chat come l'user a cui la sto indirizzando, in questo modo non posso inizializzare
    //più chat private con lo stesso user (deve essere unique)
    let ret = create_private_chat(conn, name.clone(), from.id.unwrap())?;
    println!("Created private chat: {}", ret);
    let chat = get_chat_by_name(conn, name.clone());
    let invite = create_invite(conn, NewInvite{
        id_chat: chat?.id,
        creator: from.id,
        receiver: to.id,
    });
    accept_invite(conn, invite?)?;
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

pub fn delete_user(){
    todo!()
}
pub fn update_user(){
    todo!()
}