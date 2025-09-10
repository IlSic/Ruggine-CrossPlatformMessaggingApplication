use actix_session::Session;
use actix_web::{get, web, Error, HttpResponse, Responder};
use actix_web::dev::Payload;
use diesel::Connection;
use r2d2::Pool;
use crate::models;
use crate::ops;
use crate::db::DbPool;
use crate::dto::chats::{ChatWithMessage, CreateChatRequest};
use crate::dto::invites::CreateGroupInviteRequest;
use crate::dto::users::UserDTO;
use crate::models::{NewChat, NewInvite};
use crate::ops::chat_operations::{create_group_chat, create_private_chat, get_chat_by_name, get_eligible_users_for_chat};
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


    let result = web::block(move || {
        ops::user_operations::get_last_messages(&mut conn, user_id)
    }).await;

    // TODO: migliorare gestione errori

    match result {
        Ok(res) => match res {
            Ok((chats)) => {
                let mut chats_with_message = vec![];
                for chat in chats {
                    let chat_with_message = ChatWithMessage {
                        id: chat.0.id.unwrap(),
                        name: chat.0.name,
                        creator: chat.0.creator.unwrap(),
                        chat_type: chat.0.chat_type,
                        created_at: chat.0.created_at.unwrap(),
                        last_message: Some(chat.1)
                    };
                    chats_with_message.push(chat_with_message);
                }
                Ok(HttpResponse::Ok().json(chats_with_message))
            },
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


// POST /api/chats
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
async fn get_chat_messages(pool: web::Data<DbPool>, path: web::Path<(i32, i64)>, session: Session) -> Result<HttpResponse, Error> {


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



// POST /api/chats/{chat_id}/invites
async fn send_invites(pool: web::Data<DbPool>, path: web::Path<i32>, session: Session, payload: web::Json<CreateGroupInviteRequest>) -> Result<HttpResponse, Error> {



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

    let chat_id = path.into_inner();
    // TODO: controllare se la chat esiste e se l'utente è il creatore

    let receiver_ids = payload.receiver_ids.clone();


    // TODO: check dell'esistenza dei ricevitori
    // TODO: decidere cosa fare coi pending invites
    let result = web::block(move || {
        conn.transaction::<_, diesel::result::Error, _>(|conn| {
            for receiver_id in receiver_ids {
                let new_invite = NewInvite {
                    id_chat: Some(chat_id),
                    creator: Some(user_id),
                    receiver: Some(receiver_id),
                };
                if let Err(e) = create_invite(conn, new_invite) {
                    println!("Errore create_invite per receiver_id {}: {:?}", receiver_id, e);
                    // Stampa anche il tipo di errore
                    if let diesel::result::Error::DatabaseError(kind, info) = &e {
                        println!("Tipo errore DB: {:?}, Info: {:?}", kind, info.message());
                    }
                    return Err(diesel::result::Error::RollbackTransaction);
                }
            }
            Ok(())
        })
    }).await;

    if let Ok(Err(e)) = result {
        // Errore nella transazione (es. RollbackTransaction)
        return Err(actix_web::error::ErrorBadRequest(format!("Errore creando inviti: {}", e)));
    } else if let Err(e) = result {
        // Errore async (es. thread panicked)
        return Err(actix_web::error::ErrorInternalServerError(format!("Errore interno: {}", e)));
    }


    println!("{:?}", result);
    Ok(HttpResponse::Created().finish())


}


// GET /api/chats/{chat_id}/users_to_invite
async fn get_users_to_invite(pool: web::Data<DbPool>, path: web::Path<i32>, session: Session) -> Result<HttpResponse, Error> {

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

    let chat_id = path.into_inner();

    let users = match get_eligible_users_for_chat(&mut conn, chat_id) {
        Ok(res) => res,
        Err(_) => return Err(actix_web::error::ErrorNotFound("wrong id"))
    };

    let mut users_dto = vec![];

    for user in users {
        let user_dto = UserDTO {
            id: user.id.unwrap(),
            username: user.username,
            name: user.name,
            surname: user.surname,
            age: user.age.unwrap()
        };
        users_dto.push(user_dto);
    };

    Ok(HttpResponse::Ok().json(users_dto))


}



pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/chats")
            .service(web::resource("")
                .route(web::get().to(list_user_chats))
                .route(web::post().to(create_new_chat)))
            .service(web::resource("/{chat_id}/messages/{num_messages}").route(web::get().to(get_chat_messages)))
            .service(web::resource("/{chat_id}/invites").route(web::post().to(send_invites)))
            .service(web::resource("/{chat_id}/users_to_invite").route(web::get().to(get_users_to_invite)))
    );
}
