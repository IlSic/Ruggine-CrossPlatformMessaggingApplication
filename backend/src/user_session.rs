use actix::{Actor, ActorContext, Addr, AsyncContext, Handler, StreamHandler};
use crate::chat_server::{ChatMessage, ChatServer, RegisterUser};
use actix_web_actors::ws;
use actix_web_actors::ws::{Message, ProtocolError};
use crate::dto::messages::{IncomingMessage, MessageWithUsername};

pub struct UserSession {
    pub user_id: i32,
    pub server: Addr<ChatServer>
}

impl Actor for UserSession {
    type Context = ws::WebsocketContext<Self>;

    fn started(&mut self, ctx: &mut Self::Context) {
        println!("started");
        let recipient = ctx.address().recipient();
        self.server.do_send(RegisterUser {
            user_id: self.user_id,
            addr: recipient
        });
    }

}

impl Handler<ChatMessage> for UserSession {
    type Result = ();

    fn handle(&mut self, msg: ChatMessage, ctx: &mut Self::Context) -> Self::Result {
        let payload = serde_json::to_string(&msg).unwrap_or("{}".to_string());
        ctx.text(payload);
    }

}

impl StreamHandler<Result<ws::Message, ws::ProtocolError>> for UserSession {
    fn handle(&mut self, item: Result<Message, ProtocolError>, ctx: &mut Self::Context) {
        match item {
            Ok(ws::Message::Text(text)) => {
                if let Ok(parsed) = serde_json::from_str::<IncomingMessage>(&text) {
                    println!("{:?}", parsed);
                    let created_at = chrono::Utc::now().naive_utc();
                    let msg = ChatMessage {
                        id_chat: parsed.chat_id,
                        id_sender: self.user_id,
                        content: parsed.text,
                        created_at: chrono::NaiveDateTime::from_timestamp(0, 0), // placeholder
                        username: String::new(), // placeholder
                    };
                    match self.server.try_send(msg){
                        Ok(res) => {
                            println!("{:?}", res);
                        },
                        Err(e) => {
                            eprintln!("Errore nell'invio al server {:?}", e);
                        }
                    }
                }
            },
            Ok(ws::Message::Ping(ping)) => ctx.pong(&ping),
            Ok(ws::Message::Close(_)) => ctx.stop(),
            _ => ()
        }
    }
}