use crate::api::state::AppState;
use axum::{
    Json,
    extract::{Path, State},
};
use fluxion_app::dto::user::{GetUserPath, UserResponse};
use fluxion_core::error::service_error::ServiceResult;

pub async fn get_user(
    State(state): State<AppState>,
    Path(id): Path<String>,
) -> ServiceResult<Json<UserResponse>> {
    // Parse path req as either Uuid or Email
    let id: GetUserPath = id.parse()?;

    // Query the user depending on the identifier type
    let user = match id {
        GetUserPath::Id(uuid) => state.user_service.get_user_by_id(uuid).await?,
        GetUserPath::Email(email) => state.user_service.get_user_by_email(email).await?,
    };

    // Respond with the found user
    Ok(Json(user))
}
