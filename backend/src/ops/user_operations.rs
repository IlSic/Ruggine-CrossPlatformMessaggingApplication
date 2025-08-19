use diesel::{sql_query, RunQueryDsl, SqliteConnection};
use crate::db;
use crate::schema::*;
use crate::models::*;

use diesel::prelude::*;
use diesel::sql_types::Text;
use crate::models::User;
use crate::schema::users;

pub fn push_user(conn: &mut SqliteConnection, user: NewUser) -> QueryResult<usize> {
    diesel::insert_into(users::table)
        .values(&user)
        .execute(conn)
}

pub fn get_user_by_username(conn: &mut SqliteConnection, uname: String) -> QueryResult<User> {
    users::table
        .filter(users::username.eq(uname))
        .first(conn)
}

pub fn delete_user(){
    todo!()
}
pub fn update_user(){
    todo!()
}