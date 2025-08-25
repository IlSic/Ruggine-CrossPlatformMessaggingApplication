use actix_session::Session;
use actix_web::{get, web, Error, HttpResponse, Responder};
use actix_web::dev::Payload;
use r2d2::Pool;
use crate::models;
use crate::ops;
use crate::db::DbPool;
use crate::dto::chats::CreateChatRequest;
use crate::models::{NewChat, NewInvite};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name};
use crate::ops::invite_operations::create_invite;
use crate::ops::message_operations::get_last_x_messages;
use crate::ops::user_operations::{get_user_by_id, initiate_group_chat, initiate_private_chat};

// GET /api/chats
async fn list_user_chats(pool: web::Data<DbPool>, session: Session) -> Result<HttpResponse, Error> {

    let user_id = session.get::<i32>("user_id")?;
    if user_id.is_none() {
        return Err(actix_web::error::ErrorUnauthorized("Non autenticato"))
    }
    let user_id = user_id.unwrap();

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


// POST /api/chats/new
async fn create_new_chat(pool: web::Data<DbPool>, session: Session, payload: web::Json<CreateChatRequest>) -> Result<HttpResponse, Error> {


    let user_id = session.get::<i32>("user_id")?;
    if user_id.is_none() {
        return Err(actix_web::error::ErrorUnauthorized("Non autenticato"))
    }
    let user_id = user_id.unwrap();


    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };

    let creator = get_user_by_id(&mut conn, user_id).unwrap();
    let members_ids = payload.user_ids.clone();

    if payload.is_group == 1 { // using the same endpoint for group and private chat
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
    Ok(HttpResponse::Created().finish())
}




// GET /api/chats/{chat_id}/messages/{num_messages}
async fn get_chat_messages(pool: web::Data<DbPool>, path: web::Path<(i32, i64)>) -> Result<HttpResponse, Error> {

    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };

    let (chat_id, num_messages) = path.into_inner();

    let messages_list = web::block(move || {
        get_last_x_messages(&mut conn, chat_id, num_messages)
    }).await;

    match messages_list {
        Ok(result) => match result {
            Ok(messages) => Ok(HttpResponse::Ok().json(messages)),
            Err(e) => {
                println!("Errore da get_last_x_messages: {:?}", e);
                Err(actix_web::error::ErrorInternalServerError("Errore nella query"))
            }
        },
        Err(e) => {
            println!("Errore da web::block: {:?}", e);
            Err(actix_web::error::ErrorInternalServerError("Errore interno async"))
        }
    }




}



// GET /api/chats/{chat_id}/invites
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
            .service(web::resource("/{chat_id}/messages/{num_messages}").route(web::get().to(get_chat_messages)))
            // .service(web::resource("/{chat_id}/invites").route(web::get().to(get_chat_invites)))
            // .service(web::resource("/{chat_id}/ws
            // .service(chat_websocket) // da implementare
    );
}
