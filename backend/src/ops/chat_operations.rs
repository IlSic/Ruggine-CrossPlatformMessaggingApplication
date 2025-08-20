use diesel::prelude::*;
use crate::schema::{chats, invites, users};   // ✅ schema import
use crate::models::{Chat, Invite, NewChat, User};    // ✅ model import



pub fn create_group_chat(conn: &mut SqliteConnection, title: String) -> QueryResult<usize> {
    use crate::schema::chats;

    let new_chat = NewChat {
        name: title,
        chat_type: "group".to_string(),
    };

    diesel::insert_into(chats::table)
        .values(&new_chat)
        .execute(conn)
}

pub fn create_private_chat(conn: &mut SqliteConnection, title: String) -> QueryResult<usize> {

    let new_chat = NewChat {
        name: title.to_string(),
        chat_type: "private".to_string(),
    };

    diesel::insert_into(chats::table)
        .values(&new_chat)
        .execute(conn)
}

pub fn get_chat_by_name(conn: &mut SqliteConnection, uname: String) -> QueryResult<Chat> {
    chats::table
        .filter(chats::name.eq(uname))
        .first(conn)
}

//discards the pending chats
pub fn get_chats_for_user(conn: &mut SqliteConnection, user_id_val: i32) -> QueryResult<Vec<Chat>> {

    chats::table
        .filter(
            chats::id.eq_any(
                invites::table
                    .select(invites::id_chat)
                    .filter(
                        invites::receiver
                            .eq(user_id_val)
                            .and(invites::pending.eq(false))
                            .or(invites::creator.eq(user_id_val))
                    )
            )
        )
        .load::<Chat>(conn)
}


pub fn delete_chat(){
    todo!()
}
pub fn update_chat(){
    todo!()
}