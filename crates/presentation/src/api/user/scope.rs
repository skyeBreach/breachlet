use axum::Router;
use axum::routing::get;

use crate::api::state::AppState;
use crate::api::user::handlers::get_user;

pub fn build_user_handler() -> Router<AppState> {
    Router::new().route("/{id}", get(get_user))
}
