pub mod routes;

pub mod schema;
pub mod models;
pub mod db;
pub mod ops;
mod dto;
mod middlewares;
mod chat_server;
mod user_session;
mod logger;

use actix::Actor;
use actix_session::SessionMiddleware;
use actix_session::storage::CookieSessionStore;
use actix_web::{web, App, HttpServer, Responder};
use actix_web::cookie::Key;
use actix_web::middleware::Logger;
use crate::db::{create_pool};


use crate::routes::{auth, chats, users, invites};
use env_logger;
use log::LevelFilter;
use crate::chat_server::ChatServer;
use crate::logger::start_cpu_logger;
use crate::middlewares::auth::AuthMiddleware;
use crate::routes::ws::ws_route;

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

    let server = ChatServer::new(web::Data::new(pool.clone())).start();

    HttpServer::new(move || {
        App::new()
            .wrap(Logger::default())
            .wrap(SessionMiddleware::new(
                CookieSessionStore::default(),
                secret_key.clone()
            ))
            .app_data(web::Data::new(server.clone()))
            .app_data(web::Data::new(pool.clone()))
            .route("/ws", web::get().to(ws_route))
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
