///|
pub struct CapnpError {
  message : String
  location : String?
}

pub fn CapnpError::to_string(self : CapnpError) -> String {
  match self.location {
    Some(loc) => "\{self.message} at \{loc}"
    None => self.message
  }
}
