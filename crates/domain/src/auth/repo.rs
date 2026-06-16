use async_trait::async_trait;

use fluxion_core::error::repository_error::RepositoryResult;
use uuid::Uuid;

use crate::auth::entity::UserAuthMethod;

#[async_trait]
pub trait AuthRepository: Send + Sync {
    async fn find_user_auth_method_by_id(
        &self,
        id: Uuid,
    ) -> RepositoryResult<Option<UserAuthMethod>>;
}
