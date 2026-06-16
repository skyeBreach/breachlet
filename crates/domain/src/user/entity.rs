use chrono::{DateTime, Utc};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

use crate::{user::error::UserError, value_object::email::Email};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct User {
    // User Identification
    pub id: Uuid,
    pub username: String,
    pub email: Email,

    // Metadata
    pub last_login: Option<DateTime<Utc>>,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}

impl User {
    pub fn new(
        id: Uuid,
        username: String,
        email: String,
        last_login: Option<DateTime<Utc>>,
        created_at: DateTime<Utc>,
        updated_at: DateTime<Utc>,
    ) -> Result<Self, UserError> {
        Ok(Self {
            id,
            username,
            email: Email::parse(email).map_err(UserError::InvalidEmail)?,
            last_login,
            created_at,
            updated_at,
        })
    }
}
