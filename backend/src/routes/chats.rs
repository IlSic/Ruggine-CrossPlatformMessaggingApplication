use actix_session::Session;
use actix_web::{get, web, Error, HttpResponse, Responder};
use actix_web::dev::Payload;
use r2d2::Pool;
use crate::models;
use crate::ops;
use crate::db::DbPool;
use crate::dto::chat::CreateChatRequest;
use crate::models::{NewChat, NewInvite};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name};
use crate::ops::invite_operations::create_invite;
use crate::ops::user_operations::{get_user_by_id, initiate_group_chat, initiate_private_chat};

// GET /chats
async fn list_user_chats(pool: web::Data<DbPool>, session: Session) -> Result<HttpResponse, Error> {
    // TODO: implementare l'autenticazione
    let user_id = 1; // HARD CODED

    // let mut conn = pool
    //     .get()
    //     .map_err(|_| actix_web::error::ErrorInternalServerError("Db connection error"))?;

    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };


    let chat_list = web::block(move || {
        ops::chat_operations::get_chats_for_user(&mut *conn, user_id)
    }).await;

    // TODO: migliorare gestione errori

    match chat_list {
        Ok(result) => match result {
            Ok(chats) => Ok(HttpResponse::Ok().json(chats)),
            Err(e) => {
                println!("Errore da get_chats_for_user: {:?}", e);
                Err(actix_web::error::ErrorInternalServerError("Errore nella query"))
            }
        },
        Err(e) => {
            println!("Errore da web::block: {:?}", e);
            Err(actix_web::error::ErrorInternalServerError("Errore interno async"))
        }
    }


}
// POST /chats/new
async fn create_new_chat(pool: web::Data<DbPool>, session: Session, payload: web::Json<CreateChatRequest>) -> Result<HttpResponse, Error> {

    // TODO: implementare l'autenticazione
    let user_id = 1; // HARD CODED

    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };

    let creator = get_user_by_id(&mut conn, user_id).unwrap();
    let members_ids = payload.user_ids.clone();

    if payload.is_group { // using the same endpoint for group and private chat
        let mut members = vec![];
        for i in 0..members_ids.len() {
            match get_user_by_id(&mut conn, members_ids[i]) {
                Ok(member) => members.push(member),
                Err(e) => {
                    println!("Errore 1 {}", e);
                    return Err(actix_web::error::ErrorInternalServerError("Db connection error"))
                }
            }
        }
        match initiate_group_chat(&mut *conn, creator, members, payload.name.clone()) {
            Ok(_) => (),
            Err(e) => {
                println!("Errore 2 {}", e);
                return Err(actix_web::error::ErrorInternalServerError("Db connection error"))
            }

        }

    } else { // private chat
        match get_user_by_id(&mut conn, members_ids[0]) {
            Ok(receiver) => {
                if initiate_private_chat(&mut conn, creator, receiver).is_err() {
                    println!("Errore 3");
                    return Err(actix_web::error::ErrorInternalServerError("Db connection error"))
                }
            },
            Err(e) => {
                println!("Errore 4 {}", e);
                return Err(actix_web::error::ErrorInternalServerError("Db connection error"))
            }
        }
    }
    Ok(HttpResponse::Ok().finish())
}

// POST /chats/group


// GET /chats/{chat_id}/messages
// async fn get_chat_messages(pool: web::Data<DbPool>, path: web::Path<i32>, _session: Session) -> Result<HttpResponse, Error> {
//
//     // TODO: implementare l'autenticazione
//     let user_id = 1; // HARD CODED
//
//     let mut conn = match pool.get() {
//         Ok(c) => c,
//         Err(e) => {
//             println!("Errore ottenendo connessione dal pool: {:?}", e);
//             return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
//         }
//     };
//
//     match
//
// }



// GET /chats/{chat_id}/invites
// async fn get_chat_invites(pool: web::Data<DbPool>, path: web::Path<i32>, _session: Session) -> Result<HttpResponse, Error> {
//
//     let chat_id = path.into_inner();
//
//     // TODO: implementare l'autenticazione
//     let user_id = 1; // HARD CODED
//
//     let mut conn = match pool.get() {
//         Ok(c) => c,
//         Err(e) => {
//             println!("Errore ottenendo connessione dal pool: {:?}", e);
//             return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
//         }
//     };
//
//     match
//
// }

// /chats/{chat_id}/ws
// websocket connection for chat messages


pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/chats")
            .service(web::resource("").route(web::get().to(list_user_chats)))
            .service(web::resource("/new").route(web::post().to(create_new_chat)))
            // .service(web::resource("/{chat_id}/messages").route(web::get().to(get_chat_messages)))
            // .service(web::resource("/{chat_id}/invites").route(web::get().to(get_chat_invites)))
            // .service(web::resource("/{chat_id}/ws
            // .service(chat_websocket) // da implementare
    );
}
