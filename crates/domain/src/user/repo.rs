use async_trait::async_trait;
use fluxion_core::error::repository_error::RepositoryResult;
use uuid::Uuid;

use crate::user::entity::User;

#[async_trait]
pub trait UserRepository: Send + Sync {
    async fn find_by_id(
        &self,
        id: Uuid,
    ) -> RepositoryResult<Option<User>>;

    async fn find_by_email(
        &self,
        email: String,
    ) -> RepositoryResult<Option<User>>;

    async fn find_all(&self) -> RepositoryResult<Vec<User>>;
}
