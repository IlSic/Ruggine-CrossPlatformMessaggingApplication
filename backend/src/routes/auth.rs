use serde::Deserialize;
use actix_web::{post, web, HttpResponse, Responder};
use actix_web::web::Json;

#[derive(Deserialize)]
pub struct LoginRequest {
    pub username: String,
    pub password: String,
}


#[post("/login")]
async fn login(form: web::Json<LoginRequest>) -> impl Responder {
    // logica per l'autenticazione (auth_service)

    // response con body per provare la route, quando ci sarà il servizio di autenticazione
    // dovrà invece restituire un token
    HttpResponse::Ok().body(format!("Ciao {}, login effettuato!", form.username))
}
