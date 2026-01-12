///|
pub suberror CapnpError {
  Message(String)
  PointerOutOfBounds(Int, Int)
  InvalidPointerKind(UInt)
  InvalidData(String)
}

impl Show for CapnpError {
  pub fn to_string(self : CapnpError) -> String {
    match self {
      CapnpError::Message(msg) => msg
      CapnpError::PointerOutOfBounds(pos, limit) =>
        "Pointer at \{pos} is out of bounds (limit: \{limit})"
      CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
      CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
    }
  }
}


impl Show for CapnpError {
  pub fn to_string(self : CapnpError) -> String {
    match self {
      CapnpError::Message(msg) => msg
      CapnpError::PointerOutOfBounds(pos, limit) =>
        "Pointer at \{pos} is out of bounds (limit: \{limit})"
      CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
      CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
    }
  }
}


impl Show for CapnpError {
  pub fn to_string(self : CapnpError) -> String {
    match self {
      CapnpError::Message(msg) => msg
      CapnpError::PointerOutOfBounds(pos, limit) =>
        "Pointer at \{pos} is out of bounds (limit: \{limit})"
      CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
      CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
    }
  }
}

///|
pub impl Show for CapnpError {
  pub fn to_string(self : CapnpError) -> String {
    match self {
      CapnpError::Message(msg) => msg
      CapnpError::PointerOutOfBounds(pos, limit) =>
        "Pointer at \{pos} is out of bounds (limit: \{limit})"
      CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
      CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
    }
  }
}
