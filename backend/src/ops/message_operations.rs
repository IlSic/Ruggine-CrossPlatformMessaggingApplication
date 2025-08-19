use diesel::prelude::*;
use diesel::sql_query;

use crate::models::{Message, NewMessage};




pub fn send_message(conn: &mut SqliteConnection, new_message: NewMessage) -> QueryResult<usize> {
    use crate::schema::messages::dsl::*;

    // Step 1: Insert new message
    diesel::insert_into(messages)
        .values(&new_message)
        .execute(conn)
}

pub fn delete_message(){
    todo!()
}
pub fn update_message(){
    todo!()
}