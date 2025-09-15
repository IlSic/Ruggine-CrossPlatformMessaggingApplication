use std::collections::HashSet;
use diesel::prelude::*;
use log::{error, warn};
use crate::dto::messages::MessageWithUsername;
use crate::models::{Message, NewMessage};
use crate::schema::{messages, users};

pub fn send_message(conn: &mut SqliteConnection, new_message: NewMessage) -> QueryResult<usize> {
    
    diesel::insert_into(messages::table)
        .values(&new_message)
        .execute(conn)
}

pub fn get_messages_from_chat(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Vec<MessageWithUsername>> {
    let result = match messages::table
        .inner_join(users::table.on(messages::sender.eq(users::id)))
        .filter(messages::id_chat.eq(chat_id))
        .select((Message::as_select(), users::username))
        .load::<(Message, String)>(conn){
            Ok(messages) => messages,
            Err(e) => { 
                error!("Failed to fetch messages, error: {:?}", e);
                return Err(e) }
    };

    let messages_with_username = result.into_iter().map(|(msg, username)| {
        MessageWithUsername {
            id: msg.id,
            id_chat: msg.id_chat,
            id_sender: msg.sender,
            content: Some(msg.text),
            created_at: msg.created_at,
            username,
        }
    }).collect();
    Ok(messages_with_username)

}
pub fn get_last_x_messages(conn: &mut SqliteConnection, chat_id: i32, x: i64) -> QueryResult<Vec<MessageWithUsername>> {
    let result = match messages::table
        .inner_join(users::table.on(messages::sender.eq(users::id)))
        .filter(messages::id_chat.eq(chat_id))
        .order(messages::created_at.desc())
        .limit(x)
        .select((Message::as_select(), users::username))
        .load::<(Message, String)>(conn){
            Ok(messages) => messages,
            Err(e) => {
                error!("Failed to fetch messages, error: {:?}", e);
                return Err(e) }
    };

    let messages_with_username = result.into_iter().map(|(msg, username)| {
        MessageWithUsername {
            id: msg.id,
            id_chat: msg.id_chat,
            id_sender: msg.sender,
            content: Some(msg.text),
            created_at: msg.created_at,
            username,
        }
    }).collect();

    Ok(messages_with_username)

}

pub fn get_last_message(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<MessageWithUsername> {
    let result: (Message, String) = match messages::table
        .inner_join(users::table.on(messages::sender.eq(users::id)))
        .filter(messages::id_chat.eq(chat_id))
        .order(messages::created_at.desc())
        .limit(1)
        .select((Message::as_select(), users::username))
        .first(conn){
            Ok(messages_and_usernames) => messages_and_usernames,
            Err(e) => {
                error!("Failed to fetch messages, error: {:?}", e);
                return Err(e) }
    };

    let message_with_username = MessageWithUsername{
        id: result.0.id,
        id_chat: result.0.id_chat,
        id_sender: result.0.sender,
        content: Some(result.0.text),
        created_at: result.0.created_at,
        username: result.1
    };

    Ok(message_with_username)

}

pub fn merge_messages(old: Vec<Message>, new: Vec<Message>) -> Vec<Message> {
    let mut set: HashSet<Message> = old.into_iter().collect();
    set.extend(new.into_iter());

    let mut merged: Vec<Message> = set.into_iter().collect();

    merged.sort_by_key(|m| m.created_at);

    merged
}
