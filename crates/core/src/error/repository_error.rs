use sqlx::types::Uuid;

// ================================================================================================================== //
//

#[derive(Debug, thiserror::Error)]
pub enum RepositoryError {
    #[error("Not found: {0}")]
    NotFound(Uuid),

    #[error("Database error: {0}")]
    DatabaseError(#[from] sqlx::Error),
}

pub type RepositoryResult<T> = Result<T, RepositoryError>;

// ================================================================================================================== //
