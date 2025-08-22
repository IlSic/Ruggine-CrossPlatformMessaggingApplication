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

// GET /users/{user_id}/invites
#[get("/users/{user_id}/invites")]
async fn list_user_invites(path: web::Path<i32>) -> impl Responder {
    // interazione col DB
    // get_invites_by_user_id(user_id)
    let user_id = path.into_inner();
    
    // fake implementation 
    // let invites_user1 = vec![
    //     models::Invite {
    //         id: 1,
    //         id_chat: 1,
    //         creator: 2,
    //         receiver: user_id,
    //         created_at: chrono::NaiveDateTime::from_timestamp(1633072800, 0), // 2021-10-01 00:00:00
    //     },
    //     models::Invite {
    //         id: 2,
    //         id_chat: 2,
    //         creator: 1,
    //         receiver: user_id,
    //         created_at: chrono::NaiveDateTime::from_timestamp(1633159200, 0), // 2021-10-02 00:00:00
    //     },
    // ];
    // 
    // let invites_user2 = vec![
    //     models::Invite {
    //         id: 3,
    //         id_chat: 3,
    //         creator: 1,
    //         receiver: user_id,
    //         created_at: chrono::NaiveDateTime::from_timestamp(1633245600, 0), // 2021-10-03 00:00:00
    //     },
    // ];
    // 
    // if user_id == 1 {
    //     HttpResponse::Ok().json(invites_user1)
    // } else if user_id == 2 {
    //     HttpResponse::Ok().json(invites_user2)
    // } else {
    //     HttpResponse::NotFound().body("User not found")
    // }
    HttpResponse::Ok()
}

pub fn config(cfg: &mut web::ServiceConfig) {
    cfg.service(
        web::scope("/users")
            .service(list_users)
            .service(list_user_invites)
    );
}

