// @generated automatically by Diesel CLI.

diesel::table! {
    chats (id) {
        id -> Nullable<Integer>,
        name -> Nullable<Text>,
        chat_type -> Text,
        created_at -> Nullable<Timestamp>,
    }
}

diesel::table! {
    invites (id) {
        id -> Nullable<Integer>,
        id_chat -> Integer,
        creator -> Integer,
        receiver -> Integer,
        created_at -> Nullable<Timestamp>,
    }
}

diesel::table! {
    messages (id) {
        id -> Nullable<Integer>,
        id_chat -> Integer,
        created_at -> Nullable<Timestamp>,
        text -> Text,
        sender -> Integer,
    }
}

diesel::table! {
    users (id) {
        id -> Nullable<Integer>,
        username -> Text,
        name -> Text,
        surname -> Text,
        age -> Nullable<Integer>,
    }
}

diesel::joinable!(invites -> chats (id_chat));
diesel::joinable!(invites -> users (creator));
diesel::joinable!(messages -> chats (id_chat));
diesel::joinable!(messages -> users (sender));

diesel::allow_tables_to_appear_in_same_query!(
    chats,
    invites,
    messages,
    users,
);
