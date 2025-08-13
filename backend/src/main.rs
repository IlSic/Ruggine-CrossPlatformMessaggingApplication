mod routes;
mod db;

use actix_web::{web, App, HttpResponse, HttpServer, Responder};
use actix_web::web::scope;
use crate::routes::auth;

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    HttpServer::new(|| {
        App::new()
            .service(
                web::scope("/api")
                    .configure(auth::config)
            )
    })
        .bind(("127.0.0.1", 8080))?
        .run()
        .await
}