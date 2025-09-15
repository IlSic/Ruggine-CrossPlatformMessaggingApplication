use actix::Addr;
use actix_session::Session;
use actix_web::{web, Error, HttpRequest, HttpResponse, error};
use actix_web_actors::ws;
use crate::chat_server::ChatServer;
use crate::user_session::UserSession;

// /ws
pub async fn ws_route(
    req: HttpRequest,
    stream: web::Payload,
    session: Session,
    server: web::Data<Addr<ChatServer>>
) -> Result<HttpResponse, Error> {
    let user_id = match session.get::<i32>("user_id")? {
        Some(id) => id,
        None => return Err(error::ErrorUnauthorized("Non Autenticato"))
    };

    let user_session = UserSession {
        user_id,
        server: server.get_ref().clone()
    };

    ws::start(user_session, &req, stream)
}

// todo domandare come si ha la connessione al db

