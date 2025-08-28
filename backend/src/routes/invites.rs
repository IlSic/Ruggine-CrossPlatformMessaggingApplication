use actix_session::Session;
use actix_web::{web, HttpResponse, Error};
use crate::db::DbPool;
use crate::models::Invite;
use crate::ops::invite_operations::{accept_invite, decline_invite, get_invite_from_id, get_pending_invites_for_user};

// GET /api/invites
async fn list_users_pending_invites(pool: web::Data<DbPool>, session: Session) -> Result<HttpResponse, Error> {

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
    
    let invites_list = web::block(move || {
        get_pending_invites_for_user(&mut conn, user_id)
    }).await;

    // TODO: migliorare gestione errori

    match invites_list {
        Ok(result) => match result {
            Ok(invites) => Ok(HttpResponse::Ok().json(invites)),
            Err(e) => {
                println!("Errore da get_pending_invites_for_user: {:?}", e);
                Err(actix_web::error::ErrorInternalServerError("Errore nella query"))
            }
        },
        Err(e) => {
            println!("Errore da web::block: {:?}", e);
            Err(actix_web::error::ErrorInternalServerError("Errore interno async"))
        }
    }
    
    
}


// PATH /api/invites/{invite_id}
async fn accept_invitation(pool: web::Data<DbPool>, session: Session, path: web::Path<i32>) -> Result<HttpResponse, Error> {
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

    let invite_id = path.into_inner();
    let invite = match get_invite_from_id(&mut conn, invite_id) {
        Ok(res) => res,
        Err(_) => return Err(actix_web::error::ErrorNotFound("wrong id"))
    };

    match accept_invite(&mut *conn, invite) {
        Ok(_) => Ok(HttpResponse::NoContent().finish()),
        Err(_) => Err(actix_web::error::ErrorInternalServerError("Db error"))
    }


}


// DELETE /api/invites/{invite_id}
async fn decline_invitation(pool: web::Data<DbPool>, session: Session, path: web::Path<i32>) -> Result<HttpResponse, Error> {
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

    let invite_id = path.into_inner();

    match decline_invite(&mut conn, invite_id) {
        Ok(_) => Ok(HttpResponse::NoContent().finish()),
        Err(e) => {
            println!("{:?}", e);
            Err(actix_web::error::ErrorNotFound("wrong id"))
        }
    }
}


pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/invites")
            .service(web::resource("").route(web::get().to(list_users_pending_invites)))
            .service(web::resource("/{invite_id}")
                .route(web::patch().to(accept_invitation))
                .route(web::delete().to(decline_invitation)))
    );
}