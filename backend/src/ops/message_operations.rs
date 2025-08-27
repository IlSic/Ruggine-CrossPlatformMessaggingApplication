use std::collections::HashSet;
use diesel::prelude::*;
use diesel::sql_query;

use crate::models::{Message, NewMessage};
use crate::schema::chats::id;
use crate::schema::{messages, users};

pub fn send_message(conn: &mut SqliteConnection, new_message: NewMessage) -> QueryResult<usize> {
    use crate::schema::messages::dsl::*;

    // Step 1: Insert new message
    diesel::insert_into(messages)
        .values(&new_message)
        .execute(conn)
}

pub fn get_messages_from_chat(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Vec<(Message, String)>> {
    messages::table
        .inner_join(users::table.on(messages::sender.eq(users::id)))
        .filter(messages::id_chat.eq(chat_id))
        .select((Message::as_select(), users::username))
        .load::<(Message, String)>(conn)
}
pub fn get_last_x_messages(conn: &mut SqliteConnection, chat_id: i32, x: i64) -> QueryResult<Vec<(Message, String)>> {
    messages::table
        .inner_join(users::table.on(messages::sender.eq(users::id)))
        .filter(messages::id_chat.eq(chat_id))
        .order(messages::created_at.desc())
        .limit(x)
        .select((Message::as_select(), users::username))
        .load::<(Message, String)>(conn)
}
/*
pub fn get_last_x_messages(conn: &mut SqliteConnection, chat_id: i32, x: i64) -> QueryResult<Vec<Message>> {
    messages::table
        .filter(messages::id_chat.eq(chat_id))
        .order(messages::created_at.desc())
        .limit(x)
        .load::<Message>(conn)
}
*/

pub fn merge_messages(old: Vec<Message>, new: Vec<Message>) -> Vec<Message> {
    let mut set: HashSet<Message> = old.into_iter().collect();
    set.extend(new.into_iter());

    let mut merged: Vec<Message> = set.into_iter().collect();

    merged.sort_by_key(|m| m.created_at);

    merged
}
pub fn delete_message(){
    todo!()
}
pub fn update_message(){
    todo!()
}