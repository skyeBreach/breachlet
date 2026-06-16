use axum::{Router, routing::get};
use fluxion_core::error::AppResult;

use crate::api::{health::handlers::health, state::AppState, user::scope::build_user_handler};

pub async fn build_router(app_state: AppState) -> AppResult<Router> {
    Ok(Router::new()
        .route("/health", get(health))
        .nest("/user", build_user_handler())
        .with_state(app_state))
}
