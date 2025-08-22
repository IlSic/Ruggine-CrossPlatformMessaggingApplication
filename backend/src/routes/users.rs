use actix_web::{get, web, HttpResponse, Responder};
use crate::models;

// GET /users
#[get("/users")]
async fn list_users() -> impl Responder {
    // interazione col DB
    // fake implementation
    // let user1 = models::User {
    //     id: 1,
    //     username: String::from("sic"),
    //     name: String::from("Simone"),
    //     surname: String::from("Iachino"),
    //     age: Some(24)
    // 
    // };
    // let user2 = models::User {
    //     id: 2,
    //     username: String::from("dadda"),
    //     name: String::from("Davide"),
    //     surname: String::from("Reverberi"),
    //     age: Some(23)
    // 
    // };
    // let users = vec![user1, user2];
    HttpResponse::Ok()
}



pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/users")
            .service(list_users)
    );
}

