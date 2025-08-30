pub mod routes;

pub mod schema;
pub mod models;
pub mod db;
pub mod ops;
mod dto;
mod middlewares;
mod logger;

use actix_session::SessionMiddleware;
use actix_session::storage::CookieSessionStore;
use actix_web::{web, App, HttpResponse, HttpServer, Responder};
use actix_web::cookie::Key;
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
use crate::logger::start_cpu_logger;
use crate::middlewares::auth::AuthMiddleware;

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    tokio::spawn(async {
        start_cpu_logger().await;
    });

/*
    env_logger::Builder::new()
        .filter_level(LevelFilter::Debug)
        .init();
*/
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
                web::scope("/api/auth")
                    .configure(auth::config)
            )
            .service(
                web::scope("/api")
                    .wrap(AuthMiddleware)
                    .configure(chats::config)
                    .configure(users::config)
                    .configure(invites::config)
            )
    })
        .bind(("127.0.0.1", 8080))?
        .run()
        .await
}
