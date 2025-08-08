mod routes;

use actix_web::{web, App, HttpResponse, HttpServer, Responder};




#[actix_web::main]
async fn main() -> std::io::Result<()> {
    HttpServer::new(|| {
        App::new()
            .service(routes::auth::login)
    })
        .bind(("127.0.0.1", 8080))?
        .run()
        .await
}