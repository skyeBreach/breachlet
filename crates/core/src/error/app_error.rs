// ================================================================================================================== //
//

#[derive(Debug, thiserror::Error)]
pub enum AppError {
    #[error("Config Parse Error: {0}")]
    Config(#[from] config::ConfigError),
    #[error("Database Error: {0}")]
    Database(#[from] sqlx::error::Error),
    #[error("Database Migration Error: {0}")]
    DatabaseMigration(#[from] sqlx::migrate::MigrateError),
    #[error("Internal Server Error: {0}")]
    Internal(#[from] anyhow::Error),
}

pub type AppResult<T> = Result<T, AppError>;

// ================================================================================================================== //
