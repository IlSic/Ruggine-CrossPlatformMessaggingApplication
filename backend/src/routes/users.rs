use actix_web::{get, web, Error, HttpResponse};
use crate::db::DbPool;
use crate::ops::user_operations::get_all_users;

// GET /users

async fn list_users(pool: web::Data<DbPool>) -> Result<HttpResponse, Error> {

    let mut conn = match pool.get() {
        Ok(c) => c,
        Err(e) => {
            println!("Errore ottenendo connessione dal pool: {:?}", e);
            return Err(actix_web::error::ErrorInternalServerError("Db connection error"));
        }
    };

    let users_list = web::block(move || {
        get_all_users(&mut conn)
    }).await;

    // TODO: migliorare gestione errori

    match users_list {
        Ok(result) => match result {
            Ok(users) => {
                println!("{:?}", users);
                Ok(HttpResponse::Ok().json(users))
            },
            Err(e) => {
                println!("Errore da get_users: {:?}", e);
                Err(actix_web::error::ErrorInternalServerError("Errore nella query"))
            }
        },
        Err(e) => {
            println!("Errore da web::block: {:?}", e);
            Err(actix_web::error::ErrorInternalServerError("Errore interno async"))
        }
    }

}



pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/users")
            .service(web::resource("").route(web::get().to(list_users)))
    );
}

