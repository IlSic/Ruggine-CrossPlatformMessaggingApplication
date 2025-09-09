use diesel::{RunQueryDsl, SqliteConnection};
use crate::schema::*;
use crate::models::*;

use diesel::prelude::*;
use crate::dto::messages::MessageWithUsername;
use crate::models::{Chat, NewInvite, NewChat, Invite, User};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name, get_chats_for_user};
use crate::ops::invite_operations::{accept_invite, create_invite};
use crate::ops::message_operations::{get_last_message, get_last_x_messages};
use crate::schema::messages::dsl::messages;
use crate::schema::users;



pub fn get_last_messages(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<(Chat,MessageWithUsername)>>{
    let mut results: Vec<(Chat,MessageWithUsername)> = Vec::new();
    let chats = get_chats_for_user(conn, user_id)?;
    for chat in chats {
        let chat_id = chat.id.unwrap();
        results.push((chat, get_last_message(conn, chat_id,1)?));
    }
    Ok(results)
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
pub fn initiate_private_chat(conn: &mut SqliteConnection, from: User, to: User ) -> QueryResult<Chat> {
    let other = to.username;
    //nomino la chat come l'user a cui la sto indirizzando, in questo modo non posso inizializzare
    //più chat private con lo stesso user (deve essere unique)
    let ret = create_private_chat(conn, other.clone(), from.id.unwrap())?;
    println!("Created private chat: {}", ret);
    let chat = get_chat_by_name(conn, other.clone());
    let invite = create_invite(conn, NewInvite{
        id_chat: chat?.id,
        creator: from.id,
        receiver: to.id,
    });
    accept_invite(conn, invite?)?;
    get_chat_by_name(conn, other)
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