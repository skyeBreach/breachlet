//! User domain errors.

/// Errors that can occur when constructing or mutating a [`User`](super::User).
#[derive(Debug, thiserror::Error)]
pub enum UserError {
    #[error("Invalid username: {0}")]
    InvalidUsername(String),

    #[error("Invalid email: {0}")]
    InvalidEmail(String),
}
