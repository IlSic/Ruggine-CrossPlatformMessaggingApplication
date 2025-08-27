// @generated automatically by Diesel CLI.

diesel::table! {
    chats (id) {
        id -> Nullable<Integer>,
        name -> Text,
        creator -> Nullable<Integer>,
        chat_type -> Text,
        created_at -> Nullable<Timestamp>,
    }
}

diesel::table! {
    invites (id) {
        id -> Nullable<Integer>,
        id_chat -> Nullable<Integer>,
        creator -> Nullable<Integer>,
        receiver -> Nullable<Integer>,
        pending -> Nullable<Bool>,
        created_at -> Nullable<Timestamp>,
    }
}

diesel::table! {
    messages (id) {
        id -> Nullable<Integer>,
        id_chat -> Nullable<Integer>,
        created_at -> Nullable<Timestamp>,
        text -> Text,
        sender -> Nullable<Integer>,
    }
}

diesel::table! {
    users (id) {
        id -> Nullable<Integer>,
        username -> Text,
        name -> Text,
        surname -> Text,
        password -> Text,
        hash -> Binary,
        salt -> Binary,
        age -> Nullable<Integer>,
    }
}

diesel::joinable!(invites -> chats (id_chat));
diesel::joinable!(messages -> chats (id_chat));
diesel::joinable!(messages -> users (sender));

diesel::allow_tables_to_appear_in_same_query!(
    chats,
    invites,
    messages,
    users,
);
