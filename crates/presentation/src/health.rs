use axum::{Json, http::StatusCode, response::IntoResponse};
use breachlet_app::dto::health::{HealthResponse, HealthStatus};

pub async fn health() -> impl IntoResponse {
    let body = HealthResponse {
        status: HealthStatus::Healthy,
        version: env!("CARGO_PKG_VERSION"),
    };

    (StatusCode::OK, Json(body))
}
