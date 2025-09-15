use std::collections::HashMap;
use actix::prelude::*;
use actix_web::web;
use crate::db::DbPool;
use crate::ops::chat_operations::get_chat_members;
use actix_rt;
pub(crate) use crate::dto::messages::{ChatMessage, RegisterUser};
use crate::models::NewMessage;
use crate::ops::message_operations::send_message;
use chrono::prelude::*;
use crate::ops::user_operations::get_user_by_id;

#[derive(Clone)]
pub struct ChatServer {
    users: HashMap<i32, Recipient<ChatMessage>>,
    pool: web::Data<DbPool>
}

impl ChatServer {
    pub fn new(pool: web::Data<DbPool>) -> Self {
        ChatServer {
            users: HashMap::new(),
            pool
        }
    }
}

impl Actor for ChatServer {
    type Context = Context<Self>;

}

impl Handler<RegisterUser> for ChatServer {
    type Result = ();

    fn handle(&mut self, msg: RegisterUser, ctx: &mut Self::Context) -> Self::Result {
        self.users.insert(msg.user_id, msg.addr);
    }

}

impl Handler<ChatMessage> for ChatServer {
    type Result = ();

    fn handle(&mut self, msg: ChatMessage, _: &mut Self::Context) -> Self::Result {
        
        let pool = self.pool.clone();
        let users_map = self.users.clone();

        let id_chat = msg.id_chat;
        let id_sender = msg.id_sender;
        let text = msg.content.clone();
        let created_at = Local::now().naive_local();

        // Spawn asincrono singolo
        actix_rt::spawn(async move {

            // Primo blocco: salva il messaggio nel DB
            let send_result = web::block({
                let pool = pool.clone();
                let text = text.clone();
                move || {
                    let mut conn = pool.get().map_err(|e| {
                        diesel::result::Error::DatabaseError(
                            diesel::result::DatabaseErrorKind::Unknown,
                            Box::new(e.to_string()),
                        )
                    })?;

                    let new_message = NewMessage {
                        id_chat: Some(id_chat),
                        sender: Some(id_sender),
                        text,
                    };

                    send_message(&mut conn, new_message)
                }
            }).await;

            match send_result {
                Ok(Ok(_)) => {}
                Ok(Err(e)) => {
                    eprintln!("[ChatServer] Errore send_message: {:?}", e);
                }
                Err(e) => {
                    eprintln!("[ChatServer] Errore blocco async send_message: {:?}", e);
                }
            }

            // Secondo blocco: recupera i membri della chat
            let members_result = web::block({
                let pool = pool.clone();
                move || {
                    let mut conn = pool.get().map_err(|e| {
                        diesel::result::Error::DatabaseError(
                            diesel::result::DatabaseErrorKind::Unknown,
                            Box::new(e.to_string()),
                        )
                    })?;
                    get_chat_members(&mut conn, id_chat)
                }
            }).await;

            match members_result {
                Ok(Ok(users)) => {
                    let user_result = web::block({
                        let pool = pool.clone();
                        move || {
                            let mut conn = pool.get().map_err(|e| {
                                diesel::result::Error::DatabaseError(
                                    diesel::result::DatabaseErrorKind::Unknown,
                                    Box::new(e.to_string()),
                                )
                            })?;
                            get_user_by_id(&mut conn, id_sender)
                        }
                    }).await;

                    match user_result {
                        Ok(Ok(sender_user)) => {
                            for user in users {
                                if let Some(uid) = user.id {
                                    if let Some(recipient) = users_map.get(&uid) {
                                        let _ = recipient.do_send(ChatMessage {
                                            id_chat,
                                            id_sender,
                                            content: text.clone(),
                                            created_at,
                                            username: sender_user.username.clone(),
                                        });
                                    }
                                }
                            }
                        }
                        Ok(Err(e)) => {
                            eprintln!("[ChatServer] Errore get_chat_members: {:?}", e);
                        }
                        Err(e) => {
                            eprintln!("[ChatServer] Errore blocco async get_chat_members: {:?}", e);
                        }

                    }


                }
                Ok(Err(e)) => {
                    eprintln!("[ChatServer] Errore get_chat_members: {:?}", e);
                }
                Err(e) => {
                    eprintln!("[ChatServer] Errore blocco async get_chat_members: {:?}", e);
                }
            }


        });

    }


}