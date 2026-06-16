use async_trait::async_trait;
use fluxion_core::error::repository_error::{RepositoryError, RepositoryResult};
use fluxion_domain::user::{entity::User, repo::UserRepository};
use sqlx::PgPool;

use crate::models::user_model::UserModel;

#[derive(Clone)]
pub struct PgUserRepository {
    pool: PgPool,
}

impl PgUserRepository {
    pub fn new(pool: PgPool) -> Self {
        Self { pool }
    }
}

#[async_trait]
impl UserRepository for PgUserRepository {
    async fn find_by_id(
        &self,
        id: uuid::Uuid,
    ) -> RepositoryResult<Option<User>> {
        let result = sqlx::query_as::<_, UserModel>(
            r#"SELECT id, username, email, last_login, created_at, updated_at FROM users WHERE id = $1"#,
        )
        .bind(id)
        .fetch_optional(&self.pool)
        .await?;

        match result {
            Some(model) => Ok(Some(model.into_entity().map_err(|err| {
                RepositoryError::DatabaseError(sqlx::Error::Protocol(err.to_string()))
            })?)),
            None => Ok(None),
        }
    }

    async fn find_by_email(
        &self,
        email: String,
    ) -> RepositoryResult<Option<User>> {
        let result = sqlx::query_as::<_, UserModel>(
            r#"SELECT id, username, email, last_login, created_at, updated_at FROM users WHERE email = $1"#,
        )
        .bind(email)
        .fetch_optional(&self.pool)
        .await
        .map_err(|e| {
            tracing::error!("Failed to fetch user by username: {:?}", e);
            e
        })?;

        match result {
            Some(model) => Ok(Some(model.into_entity().map_err(|err| {
                RepositoryError::DatabaseError(sqlx::Error::Protocol(err.to_string()))
            })?)),
            None => Ok(None),
        }
    }

    async fn find_all(&self) -> RepositoryResult<Vec<User>> {
        let result = sqlx::query_as::<_, UserModel>(
            r#"SELECT id, username, email, last_login, created_at, updated_at FROM users WHERE email = $1"#,
        )
        .fetch_all(&self.pool)
        .await?;

        result
            .into_iter()
            .map(|m| {
                m.into_entity()
                    .map_err(|e| RepositoryError::DatabaseError(sqlx::Error::Protocol(e.to_string())))
            })
            .collect()
    }
}
