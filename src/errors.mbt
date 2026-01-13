///|
pub suberror CapnpError {
  Message(String)
  PointerOutOfBounds(Int, Int)
  InvalidPointerKind(UInt)
  InvalidData(String)
}

///|
pub fn CapnpError::to_string(self : CapnpError) -> String {
  match self {
    CapnpError::Message(msg) => msg
    CapnpError::PointerOutOfBounds(pos, limit) =>
      "Pointer at \{pos} is out of bounds (limit: \{limit})"
    CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
    CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
  }
}
