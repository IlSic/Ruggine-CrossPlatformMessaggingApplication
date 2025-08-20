use diesel::prelude::*;
use crate::schema::{invites, chats};   // ✅ schema import
use crate::models::{Invite, NewChat, NewInvite};
use crate::schema::invites::receiver;
// ✅ model import


pub fn create_invite(conn: &mut SqliteConnection, invite: NewInvite) -> QueryResult<Invite> {
    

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

pub fn get_pending_invites_for_user(conn: &mut SqliteConnection, user_id: i32) -> QueryResult<Vec<Invite>> {

    invites::table
        .filter(invites::receiver.eq(user_id))
        .filter(invites::pending.eq(true))
        .load::<Invite>(conn)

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