pub mod routes;

// main.rs
pub mod schema;
pub mod models;
pub mod db;

pub mod ops;
mod dto;

use actix_session::SessionMiddleware;
use actix_session::storage::CookieSessionStore;
use crate::auth::config;
use actix_web::{web, App, HttpResponse, HttpServer, Responder};
use actix_web::cookie::Key;
use actix_web::web::scope;
use diesel::SqliteConnection;
use r2d2::Pool;
use crate::db::{create_pool, establish_connection};
use crate::models::{NewInvite, NewUser};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chats_for_user};
use crate::ops::invite_operations::create_invite;
use crate::ops::user_operations::{get_user_by_username, push_user};

use crate::routes::{auth, chats, users, invites};
use r2d2_sqlite::SqliteConnectionManager;
use env_logger;
use log::LevelFilter;

#[actix_web::main]
async fn main() -> std::io::Result<()> {

    env_logger::Builder::new()
        .filter_level(LevelFilter::Debug)
        .init();

    // DB connection
    let pool = create_pool();

    let secret_key = Key::generate(); // chiave segreta temporanea

    HttpServer::new(move || {
        App::new()
            .wrap(SessionMiddleware::new(
                CookieSessionStore::default(),
                secret_key.clone()
            ))
            .app_data(web::Data::new(pool.clone()))
            .service(
                web::scope("/api")
                    // .configure(auth::config)
                    .configure(chats::config)
                    // .configure(users::config)
                    .configure(invites::config)
            )
    })
        .bind(("127.0.0.1", 8080))?
        .run()
        .await
}

// fn main() {
//     let connection = &mut establish_connection();
//
//     let ret = push_user(connection, NewUser{
//         username: String::from("Guido"),
//         name: String::from("Matteo"),
//         surname: String::from("Guidetti"),
//         password: String::from("Password1234"),
//     });
//
//     let ret = push_user(connection, NewUser{
//         username: String::from("Gabonga"),
//         name: String::from("Guob"),
//         surname: String::from("gab"),
//         password: String::from("Password1234"),
//     });
//
//
//     println!("{:?}", ret);
//     let ret1 = get_user_by_username(connection,"Guido".to_string());
//
//
//     let ret2 = get_user_by_username(connection,"Gabonga".to_string());
//
//
//     let ret = create_private_chat(connection, "guidostorto");
//     println!("ret: {:?}", ret);
//
//     let ret = get_chat_by_username(connection, "guidostorto".to_string());
//     println!("ret: {:?}", ret);
//
//     let ret = create_invite(connection, NewInvite{
//         id_chat: ret.unwrap().id,
//         creator: ret1.unwrap().id,
//         receiver: ret2.unwrap().id,
//     });
//
//     let ret2 = get_user_by_username(connection,"Gabonga".to_string());
//
//
//     let ret = create_group_chat(connection, "guidoscemo".to_string());
//     println!("ret: {:?}", ret);
//
//     let ret = get_chats_for_user(connection, ret2.unwrap().id.unwrap());
//
//     println!("ret: {:?}", ret);
// }