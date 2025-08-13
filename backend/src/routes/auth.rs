use actix_session::Session;
use serde::Deserialize;
use actix_web::{post, web, HttpResponse, Responder};
use actix_web::web::Json;

#[derive(Deserialize)]
pub struct LoginRequest {
    pub username: String,
    pub password: String,
}


#[post("/login")]
async fn login(
    form: Json<LoginRequest>,
    session: Session,
) -> impl Responder {
    // TODO: verifica le credenziali nel DB
    // fake verifica
    if form.username == "Sandro" && form.password == "cumanandro123" {
        session.insert("user", &form.username).unwrap();
        HttpResponse::Ok().body(format!("Ciao {}, login effettuato!", form.username))
    } else {
        HttpResponse::Unauthorized().body("Credenziali non valide")
    }

}

pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/auth")
            .service(login)
    );
}

