///|
pub suberror CapnpError {
  Message(String)
  PointerOutOfBounds(Int32, Int32)
  InvalidPointerKind(UInt32)
  InvalidData(String)
  InvalidPointer(String)
  InvalidList(String)
  InvalidText(String)
  TraversalLimitExceeded(Int32)
}

///|
pub fn CapnpError::to_string(self : CapnpError) -> String {
  match self {
    CapnpError::Message(msg) => msg
    CapnpError::PointerOutOfBounds(pos, limit) =>
      "Pointer at \{pos} is out of bounds (limit: \{limit})"
    CapnpError::InvalidPointerKind(kind) => "Invalid pointer kind: \{kind}"
    CapnpError::InvalidData(msg) => "Invalid data: \{msg}"
    CapnpError::InvalidPointer(msg) => "Invalid pointer: \{msg}"
    CapnpError::InvalidList(msg) => "Invalid list: \{msg}"
    CapnpError::InvalidText(msg) => "Invalid text: \{msg}"
    CapnpError::TraversalLimitExceeded(limit) =>
      "Traversal limit exceeded: \{limit}"
  }
}
