use actix_session::Session;
use serde::Deserialize;
use actix_web::{post, web, Error, HttpResponse, Responder};
use actix_web::web::Json;
use crate::db::DbPool;
use crate::dto::users::LoginRequest;
use crate::ops::user_operations::get_user_by_username;

// POST /api/auth/login
async fn login(
    pool: web::Data<DbPool>,
    payload: Json<LoginRequest>,
    session: Session,
) -> Result<HttpResponse, Error> {

    if session.get::<i32>("user_id")?.is_some() {
        return Err(actix_web::error::ErrorBadRequest("Utente già autenticato"))
    }

    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };

    let req_username = payload.username.clone();
    let req_password = payload.password.clone();


    match get_user_by_username(&mut conn, req_username) {
        Ok(user) => {
            let password = user.password;
            let user_id = user.id;
            if req_password == password {
                let _ = session.insert("user_id", user_id);
                Ok(HttpResponse::Created().finish())
            } else {
                Err(actix_web::error::ErrorUnauthorized("Credenziali errate"))
            }
        },
        // TODO: controllare che tipo di errore è (not found ecc.)
        Err(_) =>  Err(actix_web::error::ErrorInternalServerError("Db connection error"))
    }

}

pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::resource("/login").route(web::post().to(login))
    );
}

