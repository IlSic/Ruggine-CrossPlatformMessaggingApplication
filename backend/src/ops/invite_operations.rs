use diesel::prelude::*;
use crate::schema::{invites, chats};
use crate::models::{Invite, NewChat, NewInvite};
use crate::ops::chat_operations::get_chat_by_id;
use crate::ops::user_operations::get_user_by_id;
use thiserror::Error;
use diesel::result::{Error, QueryResult};
use log::{error, warn};
use crate::dto::invites::InviteWithChatName;

pub fn create_invite(conn: &mut SqliteConnection, invite: NewInvite) -> QueryResult<Invite> {

    let chat = match get_chat_by_id(conn, invite.id_chat.unwrap()){
        Ok(chat) => chat,
        Err(e) => {
            error!("Failed to fetch chat by id, error: {:?}", e);
            return Err(e)
        }
    };
    let creator = match get_user_by_id(conn, invite.creator.unwrap()){
        Ok(user) => user,
        Err(e) => {
            error!("Failed to fetch user by id, error: {:?}", e);
            return Err(e)
        }
    };

    if chat.creator != creator.id {
        return Err(Error::DatabaseError(
            diesel::result::DatabaseErrorKind::CheckViolation,
            Box::new("Invite creator and chat creator don't match".to_string()),
        ));
    }

    match diesel::insert_into(invites::table)
        .values(&invite)
        .execute(conn){
        Ok(rows_inserted) => {
            invites::table
            .order(invites::id.desc())
            .first::<Invite>(conn)},
        Err(e) => {
            error!("Failed to insert invite, error: {:?}", e);
            Err(e)
        }
    }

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

pub fn get_pending_invites_for_user(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<InviteWithChatName>> {
    let results = match invites::table
        .inner_join(chats::table.on(invites::id_chat.eq(chats::id)))
        .filter(invites::receiver.eq(user_id))
        .filter(invites::pending.eq(true))
        .select((Invite::as_select(), chats::name))
        .load::<(Invite, String)>(conn){
            Ok(invites) => invites,
            Err(e) => {
                error!("Failed to fetch pending invites, error: {:?}", e);
                return Err(e) }
    };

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
