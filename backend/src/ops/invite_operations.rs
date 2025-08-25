use diesel::prelude::*;
use crate::schema::{invites, chats};   // ✅ schema import
use crate::models::{Invite, NewChat, NewInvite};
use crate::ops::chat_operations::get_chat_by_id;
use crate::ops::user_operations::get_user_by_id;
use thiserror::Error;
use diesel::result::QueryResult;
use crate::dto::invites::InviteWithChatName;

#[derive(Debug, Error)]
pub enum InviteError {
    #[error("You're not the creator of this chat")]
    NotCreator(#[source] diesel::result::Error),
}

pub fn create_invite(conn: &mut SqliteConnection, invite: NewInvite) -> QueryResult<Invite> {

    let chat = get_chat_by_id(conn, invite.id_chat.unwrap())?;
    let creator = get_user_by_id(conn, invite.creator.unwrap())?;

    //controlla se è il creatore della chat
    if chat.creator != creator.id {
        return Err(diesel::result::Error::NotFound.into());
    }

    diesel::insert_into(invites::table)
        .values(&invite)
        .execute(conn)?;

    // Then fetch the last inserted row
    invites::table
        .order(invites::id.desc())
        .first::<Invite>(conn)
}

pub fn accept_invite(conn: &mut SqliteConnection, invite: Invite) -> QueryResult<usize> {
    diesel::update(invites::table.filter(invites::id.eq(invite.id)))
        .set(invites::pending.eq(false))
        .execute(conn)
}

pub fn get_invite_from_id(conn: &mut SqliteConnection, invite_id: i32) -> QueryResult<Invite> {
    invites::table
        .filter(invites::id.eq(invite_id))
        .first::<Invite>(conn)
}

// pub fn get_pending_invites_for_user(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<Invite>> {
//     invites::table
//         .filter(invites::receiver.eq(user_id))
//         .filter(invites::pending.eq(true))
//         .load::<Invite>(conn)
// }

pub fn get_pending_invites_for_user(
    conn: &mut SqliteConnection,
    user_id: i32,
) -> QueryResult<Vec<InviteWithChatName>> {
    let results = invites::table
        .inner_join(chats::table.on(invites::id_chat.eq(chats::id)))
        .filter(invites::receiver.eq(user_id))
        .filter(invites::pending.eq(true))
        .select((Invite::as_select(), chats::name))
        .load::<(Invite, String)>(conn)?;

    // Mapping alla struct serializzabile
    let invites_with_name = results
        .into_iter()
        .map(|(invite, chat_name)| InviteWithChatName {
            id: invite.id,
            id_chat: invite.id_chat,
            creator: invite.creator,
            receiver: invite.receiver,
            pending: invite.pending,
            created_at: invite.created_at,
            chat_name,
        })
        .collect();

    Ok(invites_with_name)
}

pub fn decline_invite(conn: &mut SqliteConnection, invite_id: i32) -> QueryResult<usize> {
    diesel::delete(invites::table.filter(invites::id.eq(invite_id)))
        .execute(conn)
}

pub fn delete_invite(){
    todo!()
}
pub fn update_invite(){
    todo!()
}