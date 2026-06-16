use garde::{Report, rules::email::parse_email};
use serde::{Deserialize, Serialize};
use std::fmt::Display;

// ================================================================================================================== //
// Definition

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Email(String);

impl Email {
    pub fn parse(value: String) -> Result<Self, String> {
        if let Err(inner) = parse_email(value.as_str()) {
            let mut report = Report::new();
            report.append(
                garde::Path::new("email"), //
                garde::Error::new(inner.to_string()),
            );

            return Err(report.to_string());
        }

        Ok(Self(value))
    }

    pub fn as_str(&self) -> &str {
        &self.0
    }
}

// ================================================================================================================== //
// Type Casting

impl AsRef<str> for Email {
    fn as_ref(&self) -> &str {
        &self.0
    }
}

impl Display for Email {
    fn fmt(
        &self,
        f: &mut std::fmt::Formatter<'_>,
    ) -> std::fmt::Result {
        write!(f, "{}", self.0)
    }
}

// ================================================================================================================== //
// Tests

#[cfg(test)]
mod tests {
    use super::Email;
    use claims::assert_err;
    use fake::Fake;
    use fake::faker::internet::en::SafeEmail;
    use rand::SeedableRng;
    use rand::rngs::StdRng;

    #[test]
    fn empty_string_is_rejected() {
        let email_str = "".to_string();
        assert_err!(Email::parse(email_str));
    }

    #[test]
    fn missing_symbol_is_rejected() {
        let email_str = "exampletest.com".to_string();
        assert_err!(Email::parse(email_str));
    }

    #[test]
    fn empty_username_is_rejected() {
        let email_str = "@test.com".to_string();
        assert_err!(Email::parse(email_str));
    }

    #[test]
    fn missing_root_domain_is_rejected() {
        let email_str = "example@".to_string();
        assert_err!(Email::parse(email_str));
    }

    #[derive(Debug, Clone)]
    struct ValidateEmailFixture(pub String);

    impl quickcheck::Arbitrary for ValidateEmailFixture {
        fn arbitrary(g: &mut quickcheck::Gen) -> Self {
            let mut rng = StdRng::seed_from_u64(u64::arbitrary(g));
            let email = SafeEmail().fake_with_rng(&mut rng);

            Self(email)
        }
    }

    #[quickcheck_macros::quickcheck]
    fn valid_email_are_parsed_successfully(valid_email: ValidateEmailFixture) -> bool {
        Email::parse(valid_email.0).is_ok()
    }
}

// ================================================================================================================== //
