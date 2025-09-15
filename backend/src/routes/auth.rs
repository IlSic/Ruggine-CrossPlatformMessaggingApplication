use actix_session::Session;
use serde::Deserialize;
use actix_web::{error, post, web, Error, HttpResponse, Responder};
use actix_web::web::Json;
use argon2::{Argon2, PasswordHash, PasswordHasher, PasswordVerifier};
use argon2::password_hash::Salt;
use crate::db::DbPool;
use crate::dto::users::{LoginRequest, UserDTO};
use crate::ops::user_operations::{get_user_by_id, get_user_by_username};


// POST /api/auth/login
async fn login(
    pool: web::Data<DbPool>,
    payload: web::Json<LoginRequest>,
    session: Session,
) -> Result<HttpResponse, Error> {
    if session.get::<i32>("user_id")?.is_some() {
        return Err(actix_web::error::ErrorBadRequest("Utente già autenticato"));
    }

    let mut conn = pool.get().map_err(|_| {
        actix_web::error::ErrorInternalServerError("Errore connessione DB")
    })?;

    let req_username = payload.username.clone();
    let req_password = payload.password.clone();

    // get_user_by_username deve restituire Result<Option<User>, _>
    match get_user_by_username(&mut conn, req_username) {
        Ok(user) => {
            let parsed_hash = PasswordHash::new(&user.password).map_err(|_| {
                actix_web::error::ErrorInternalServerError("Formato password corrotto")
            })?;

            let argon2 = Argon2::default();

            match argon2.verify_password(req_password.as_bytes(), &parsed_hash) {
                Ok(_) => {
                    session.insert("user_id", user.id)?;
                    Ok(HttpResponse::Ok().finish())
                },
                Err(_) => Err(actix_web::error::ErrorUnauthorized("Credenziali errate")),
            }
        },
        Err(_) => Err(actix_web::error::ErrorInternalServerError("Errore DB")),
    }
}

// GET /api/auth/me
async fn get_user_info(pool: web::Data<DbPool>, session: Session) -> Result<HttpResponse, Error> {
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

    let user = match get_user_by_id(&mut conn, user_id) {
        Ok(res) => res,
        Err(_) => return Err(error::ErrorNotFound("wrong id"))
    };

    let user_dto = UserDTO {
        id: user.id.unwrap(),
        username: user.username,
        name: user.name,
        surname: user.surname,
        age: user.age.unwrap()
    };

    Ok(HttpResponse::Ok().json(user_dto))



}

pub fn config(cfg: &mut web::ServiceConfig) {
    cfg
        .service(web::resource("/login").route(web::post().to(login)))
        .service(web::resource("/me").route(web::get().to(get_user_info)));
}


