mod routes;
// main.rs
pub mod schema;
pub mod models;
pub mod db;

pub mod ops;


use actix_web::{web, App, HttpResponse, HttpServer, Responder};
use actix_web::web::scope;
use crate::db::establish_connection;
use crate::models::{NewInvite, NewUser};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chats_for_user};
use crate::ops::invite_operations::create_invite;
use crate::ops::user_operations::{get_user_by_username, initiate_group_chat, initiate_private_chat, push_user};
use crate::routes::auth;
use crate::schema::chats;

fn main() {
    let connection = &mut establish_connection();

    let ret = push_user(connection, NewUser {
        username: String::from("Guido"),
        name: String::from("Matteo"),
        surname: String::from("Guidetti"),
        password: String::from("Password1234"),
    });
    let ret = push_user(connection, NewUser {
        username: String::from("Gabonga"),
        name: String::from("Guob"),
        surname: String::from("gab"),
        password: String::from("Password1234"),
    });
    let ret1 = get_user_by_username(connection, "Guido".to_string());
    let ret2 = get_user_by_username(connection, "Gabonga".to_string());

    let ret = initiate_group_chat(connection,ret1.unwrap(),vec![ret2.unwrap()], String::from("BigBenve"));
    println!("{:?}", ret);



}
/*
#[actix_web::main]
async fn main() -> std::io::Result<()> {
    HttpServer::new(|| {
        App::new()
            .service(
                web::scope("/api")
                    .configure(auth::config)
            )
    })
        .bind(("127.0.0.1", 8080))?
        .run()
        .await
}


 */