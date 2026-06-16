use fluxion_domain::{
    user::{entity::User, error::UserError},
    value_object::email::Email,
};
use sqlx::types::chrono::{DateTime, Utc};
use uuid::Uuid;

#[derive(Debug, sqlx::FromRow)]
pub struct UserModel {
    // User Identification
    pub id: Uuid,
    pub username: String,
    pub email: String,

    // Metadata
    pub last_login: Option<DateTime<Utc>>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

impl From<&User> for UserModel {
    fn from(value: &User) -> Self {
        Self {
            id: value.id,
            username: value.username.to_string(),
            email: value.email.to_string(),
            last_login: value.last_login,
            created_at: value.created_at,
            updated_at: value.updated_at,
        }
    }
}

impl UserModel {
    pub fn into_entity(self) -> Result<User, UserError> {
        Ok(User {
            id: self.id,
            username: self.username,
            email: Email::parse(self.email).map_err(UserError::InvalidEmail)?,
            last_login: self.last_login,
            created_at: self.created_at,
            updated_at: self.updated_at,
        })
    }
}
