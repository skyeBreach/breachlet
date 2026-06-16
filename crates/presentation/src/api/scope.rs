use axum::{Router, routing::get};
use fluxion_core::error::service_error::ServiceResult;

use crate::api::{health::handlers::health, state::AppState, user::scope::build_user_handler};

pub async fn build_router(app_state: AppState) -> ServiceResult<Router> {
    Ok(Router::new()
        .route("/health", get(health))
        .nest("/user", build_user_handler())
        .with_state(app_state))
}
