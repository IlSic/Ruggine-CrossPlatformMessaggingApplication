use std::collections::HashSet;
use diesel::prelude::*;
use diesel::result::Error;
use crate::schema::{chats, invites, users};   // ✅ schema import
use crate::models::{Chat, Invite, NewChat, User};    // ✅ model import

pub fn get_eligible_users_for_chat(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Vec<User>> {

    let all_users: Vec<User> = users::table.load(conn)?;

    let creator_id = chats::table
        .filter(chats::id.eq(chat_id))
        .select(chats::creator)
        .first::<Option<i32>>(conn)?;

    let mut in_chat= invites::table
        .filter(invites::id_chat.eq(chat_id))
        .filter(invites::pending.eq(false))
        .select(invites::receiver)
        .load::<Option<i32>>(conn)?;

    in_chat.insert(0,creator_id);

    let pending = invites::table
        .filter(invites::id_chat.eq(chat_id))
        .filter(invites::pending.eq(true))
        .select(invites::receiver)
        .load::<Option<i32>>(conn)?;


    let eligible: Vec<User> = all_users
        .into_iter()
        .filter(|u| !in_chat.contains(&u.id) && !pending.contains(&u.id))
        .collect();

    Ok(eligible)
}

pub fn create_group_chat(conn: &mut SqliteConnection, creator_id: i32 ,title: String) -> QueryResult<usize> {
    use crate::schema::chats;

    let new_chat = NewChat {
        name: title,
        chat_type: "group".to_string(),
        creator: Some(creator_id),
    };

    diesel::insert_into(chats::table)
        .values(&new_chat)
        .execute(conn)
}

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

fn is_chat_unique(conn: &mut SqliteConnection, title: String) -> bool {

    // Try to find a chat with the same title
    let existing_chat =
        chats::table
            .filter(chats::name.eq(title))
            .first::<Chat>(conn);

    // If `NotFound`, it means the chat does not exist → unique
    match existing_chat {
        Ok(_) => false,   // A chat with this title already exists
        Err(diesel::result::Error::NotFound) => true, // Unique
        Err(_) => false,  // In case of unexpected error, treat as not unique
    }
}

pub fn create_private_chat(conn: &mut SqliteConnection, title: String, creator_id: i32) -> QueryResult<usize> {

    if(!is_chat_unique(conn, title.clone())) {
        return Err(Error::DatabaseError(
            diesel::result::DatabaseErrorKind::UniqueViolation,
            Box::new("Chat with this title already exists".to_string()),
        ));
    }

    let new_chat = NewChat {
        name: title.to_string(),
        chat_type: "private".to_string(),
        creator: Some(creator_id),
    };

    diesel::insert_into(chats::table)
        .values(&new_chat)
        .execute(conn)
}

pub fn get_chat_members(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Vec<User>> {

    // Partecipanti: quelli invitati che hanno accettato
    let mut participants: Vec<User> = users::table
        .inner_join(invites::table.on(invites::receiver.eq(users::id)))
        .filter(invites::id_chat.eq(chat_id))
        .filter(invites::pending.eq(false))
        .select(users::all_columns)
        .load(conn)?;

    // Aggiungi anche il creatore (una sola riga, assumiamo)
    if let Some(creator) = get_chat_creator(conn, chat_id)? {
        participants.push(creator);
    }

    Ok(participants)
}



pub fn get_chat_creator(conn: &mut SqliteConnection, chat_id: i32) -> QueryResult<Option<User>> {

    // Supponiamo che la tabella `chats` abbia `id` e `creator_id`
    users::table
        .inner_join(chats::table.on(chats::creator.eq(users::id)))
        .filter(chats::id.eq(chat_id))
        .select(users::all_columns)
        .first::<User>(conn)
        .optional()
}


pub fn get_chat_by_name(conn: &mut SqliteConnection, uname: String) -> QueryResult<Chat> {
    chats::table
        .filter(chats::name.eq(uname))
        .first(conn)
}

pub fn get_chat_by_id(conn: &mut SqliteConnection, id: i32) -> QueryResult<Chat> {
    chats::table
        .filter(chats::id.eq(id))
        .first(conn)
}

pub fn delete_chat(){
    todo!()
}
pub fn update_chat(){
    todo!()
}