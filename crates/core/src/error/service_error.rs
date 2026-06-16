use crate::error::{app_error::AppError, repository_error::RepositoryError};
use axum::{
    Json,
    http::StatusCode,
    response::{IntoResponse, Response},
};
use garde::Report;
use serde_json::json;

// ================================================================================================================== //
// Definition

#[derive(Debug, thiserror::Error)]
pub enum ServiceError {
    #[error("{0}")]
    NotFound(String),

    #[error("{0}")]
    Conflict(String),

    #[error("Validation Failed {0}")]
    Validation(#[from] Report),

    #[error("Internal server error {0}")]
    Internal(String),
}

pub type ServiceResult<T> = Result<T, ServiceError>;

// ================================================================================================================== //
// Type Casting

impl From<RepositoryError> for ServiceError {
    fn from(e: RepositoryError) -> Self {
        match e {
            RepositoryError::NotFound(id) => Self::NotFound(format!("resource {id} not found")),
            RepositoryError::DatabaseError(source) => {
                tracing::error!(?source, "database error");
                Self::Internal("database error".into())
            }
        }
    }
}

impl From<AppError> for ServiceError {
    fn from(e: AppError) -> Self {
        tracing::error!(?e, "internal error");
        Self::Internal("internal server error".into())
    }
}

// ================================================================================================================== //
// API Response

impl IntoResponse for ServiceError {
    fn into_response(self) -> Response {
        let (code, body) = match &self {
            Self::NotFound(msg) => (
                StatusCode::NOT_FOUND,
                Json(json!({
                    "reason": "NOT_FOUND",
                    "error": { "code": "NOT_FOUND", "message": msg }
                })),
            ),
            Self::Conflict(msg) => (
                StatusCode::CONFLICT,
                Json(json!({
                    "reason": "CONFLICT",
                    "error": { "message": msg }
                })),
            ),
            Self::Validation(report) => {
                let errors: Vec<serde_json::Value> = report
                    .iter()
                    .map(|(path, err)| json!({ "field": path.to_string(), "message": err.message() }))
                    .collect();

                (
                    StatusCode::BAD_REQUEST,
                    Json(json!({
                        "reason": "VALIDATION_FAILURE",
                        "error": {
                            "errors": errors
                        }
                    })),
                )
            }
            Self::Internal(msg) => (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(json!({
                    "reason": "INTERNAL_ERROR",
                    "error": { "message": msg }
                })),
            ),
        };

        (code, body).into_response()
    }
}

// ================================================================================================================== //
