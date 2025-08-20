use diesel::prelude::*;
use diesel::sql_query;

use crate::models::{Message, NewMessage};
use crate::schema::chats::id;
use crate::schema::messages;

pub fn send_message(conn: &mut SqliteConnection, new_message: NewMessage) -> QueryResult<usize> {
    use crate::schema::messages::dsl::*;

    // Step 1: Insert new message
    diesel::insert_into(messages)
        .values(&new_message)
        .execute(conn)
}

pub fn get_messages_from_chat(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Vec<Message>> {
    messages::table
        .filter(messages::id_chat.eq(chat_id))
        .load::<Message>(conn)
}

pub fn delete_message(){
    todo!()
}
pub fn update_message(){
    todo!()
}