use std::sync::Arc;

use fluxion_core::error::service_error::{ServiceError, ServiceResult};
use fluxion_domain::{user::repo::UserRepository, value_object::email::Email};
use sqlx::types::Uuid;

use crate::dto::user::UserResponse;

pub struct UserService {
    user_repo: Arc<dyn UserRepository>,
}

impl UserService {
    pub fn new(user_repo: Arc<dyn UserRepository>) -> Self {
        Self { user_repo }
    }

    pub async fn get_user_by_id(
        &self,
        id: Uuid,
    ) -> ServiceResult<UserResponse> {
        // Get user via users repo
        let user = self
            .user_repo
            .find_by_id(id)
            .await?
            .ok_or_else(|| ServiceError::NotFound(format!("Could not find user with id {}", id)))?;

        // Convert found user to response dto
        let res = UserResponse::from(user);

        Ok(res)
    }

    pub async fn get_user_by_email(
        &self,
        email: Email,
    ) -> ServiceResult<UserResponse> {
        // Get user via users repo
        let user = self
            .user_repo
            .find_by_email(email.to_string())
            .await?
            .ok_or_else(|| ServiceError::NotFound(format!("Could not find user with email {}", email)))?;

        // Convert found user to response dto
        let res = UserResponse::from(user);

        Ok(res)
    }
}
