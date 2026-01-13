///|
pub struct Decoder {
  message : Message
  current_segment : UInt
  traversal_limit : Int
  traversed : Int
}

///|
pub fn Decoder::new(message : Message) -> Decoder {
  Decoder::{
    message,
    current_segment: 0,
    traversal_limit: 67108864,
    traversed: 0,
  }
}

///|
pub fn Decoder::decode_root(self : Decoder) -> CapValue raise CapnpError {
  if self.message.segments.length() == 0 {
    raise CapnpError::Message("Message has no segments")
  }
  let first_segment = self.message.segments[0]
  if first_segment.data.length() < 8 {
    raise CapnpError::Message("First segment too small for root pointer")
  }
  let pointer_word = read_pointer(first_segment.data, 0)
  if pointer_word == 0 {
    return CapValue::Void
  }
  let parsed = parse_pointer(pointer_word)
  match parsed {
    ParsedPointer::Struct(ptr) =>
      Decoder::decode_struct(self, ptr, first_segment, 0)
    ParsedPointer::List(ptr) =>
      Decoder::decode_list(self, ptr, first_segment, 0)
    ParsedPointer::Far(ptr) => {
      let (target_segment, target_ptr) = self.resolve_far_pointer(
        ptr, first_segment,
      )
      match target_ptr {
        ParsedPointer::Struct(sptr) =>
          Decoder::decode_struct(self, sptr, target_segment, 0)
        ParsedPointer::List(lptr) =>
          Decoder::decode_list(self, lptr, target_segment, 0)
        _ =>
          raise CapnpError::Message("Unsupported pointer type in far pointer")
      }
    }
    _ => raise CapnpError::InvalidPointerKind(pointer_word & 0x3)
  }
}

///|
pub fn Decoder::resolve_far_pointer(
  self : Decoder,
  far_ptr : FarPointer,
  _segment : Segment,
) -> (Segment, ParsedPointer) raise CapnpError {
  let target_segment_id = far_ptr.segment_id.reinterpret_as_int()
  if target_segment_id >= self.message.segments.length() {
    raise CapnpError::Message(
      "Far pointer refers to non-existent segment \{target_segment_id}",
    )
  }
  let target_segment = self.message.segments[target_segment_id]
  if far_ptr.two_word {
    let offset = far_ptr.offset.reinterpret_as_int() * 8
    if offset + 8 > target_segment.data.length() {
      raise CapnpError::Message("Far pointer landing pad out of bounds")
    }
    let landing_pad = read_pointer(target_segment.data, offset)
    let parsed_landing = parse_pointer(landing_pad)
    match parsed_landing {
      ParsedPointer::Struct(sptr) =>
        (target_segment, ParsedPointer::Struct(sptr))
      ParsedPointer::List(lptr) => (target_segment, ParsedPointer::List(lptr))
      _ => raise CapnpError::Message("Unsupported landing pad pointer type")
    }
  } else {
    let offset = far_ptr.offset.reinterpret_as_int() * 8
    if offset + 8 > target_segment.data.length() {
      raise CapnpError::Message("Far pointer out of bounds")
    }
    let target_pointer = read_pointer(target_segment.data, offset)
    (target_segment, parse_pointer(target_pointer))
  }
}

///|
pub fn Decoder::decode_struct(
  self : Decoder,
  ptr : StructPointer,
  segment : Segment,
  ptr_location : Int,
) -> CapValue raise CapnpError {
  let ptr_offset_words = ptr.offset
  let data_start_word = ptr_location + 1 + ptr_offset_words
  let data_start = data_start_word * 8
  let data_size_words = ptr.data_words.to_int()
  let ptr_size_words = ptr.ptr_words.to_int()
  let data_size_bytes = data_size_words * 8
  let ptr_size_bytes = ptr_size_words * 8
  if data_start + data_size_bytes + ptr_size_bytes > segment.data.length() {
    raise CapnpError::PointerOutOfBounds(
      data_start + data_size_bytes + ptr_size_bytes,
      segment.data.length(),
    )
  }
  let data_section = segment.data[data_start:data_start + data_size_bytes]
  let ptr_section_start = data_start + data_size_bytes
  let pointers = Array::new()
  for i = 0; i < ptr_size_words; i = i + 1 {
    let ptr_offset = ptr_section_start + i * 8
    let pointer_word = read_pointer(segment.data, ptr_offset)
    let parsed = parse_pointer(pointer_word)
    match parsed {
      ParsedPointer::Struct(sptr) =>
        pointers.push(
          Decoder::decode_struct(self, sptr, segment, ptr_offset / 8),
        )
      ParsedPointer::List(lptr) =>
        pointers.push(Decoder::decode_list(self, lptr, segment, ptr_offset / 8))
      _ => pointers.push(CapValue::Void)
    }
  }
  CapValue::Struct(CapStruct::{ data: data_section, pointers })
}

///|
pub fn Decoder::decode_list(
  self : Decoder,
  ptr : ListPointer,
  segment : Segment,
  ptr_location : Int,
) -> CapValue raise CapnpError {
  let ptr_offset_words = ptr.offset
  let data_start_word = ptr_location + 1 + ptr_offset_words
  let data_start = data_start_word * 8
  match ptr.element_size {
    ListElementKind::Void =>
      CapValue::List(CapList::{
        element_type: ListElementKind::Void,
        values: [],
      })
    ListElementKind::Bit1 => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = (count + 7) / 8
      if data_start + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + byte_count,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        let byte_value = segment.data[data_start + i / 8]
        let bit = ((byte_value >> (i % 8)) & 1) != 0
        values.push(CapValue::Bool(bit))
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Bit1, values })
    }
    ListElementKind::Byte1 => {
      let count = ptr.size.reinterpret_as_int()
      if data_start + count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + count,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        values.push(CapValue::UInt8(segment.data[data_start + i]))
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Byte1, values })
    }
    ListElementKind::Byte2 => {
      let count = ptr.size.reinterpret_as_int()
      if data_start + count * 2 > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + count * 2,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        let offset = data_start + i * 2
        let val = read_int16(segment.data, offset)
        values.push(CapValue::Int16(val))
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Byte2, values })
    }
    ListElementKind::Byte4 => {
      let count = ptr.size.reinterpret_as_int()
      if data_start + count * 4 > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + count * 4,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        let offset = data_start + i * 4
        let val = read_int32(segment.data, offset)
        values.push(CapValue::Int32(val))
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Byte4, values })
    }
    ListElementKind::Byte8 => {
      let count = ptr.size.reinterpret_as_int()
      if data_start + count * 8 > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + count * 8,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        let offset = data_start + i * 8
        let val = read_int64(segment.data, offset)
        values.push(CapValue::Int64(val))
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Byte8, values })
    }
    ListElementKind::Pointer => {
      let count = ptr.size.reinterpret_as_int()
      if data_start + count * 8 > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start + count * 8,
          segment.data.length(),
        )
      }
      let values = Array::new()
      for i = 0; i < count; i = i + 1 {
        let ptr_offset = data_start + i * 8
        let pointer_word = read_pointer(segment.data, ptr_offset)
        if pointer_word == 0 {
          values.push(CapValue::Void)
        } else {
          let parsed = parse_pointer(pointer_word)
          match parsed {
            ParsedPointer::Struct(sptr) =>
              values.push(
                Decoder::decode_struct(self, sptr, segment, ptr_offset / 8),
              )
            ParsedPointer::List(lptr) =>
              values.push(
                Decoder::decode_list(self, lptr, segment, ptr_offset / 8),
              )
            _ => values.push(CapValue::Void)
          }
        }
      }
      CapValue::List(CapList::{ element_type: ListElementKind::Pointer, values })
    }
    ListElementKind::Composite =>
      raise CapnpError::Message(
        "List element type Composite not yet implemented",
      )
  }
}
