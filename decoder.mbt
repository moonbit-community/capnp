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
    ParsedPointer::Struct(ptr) => Decoder::decode_struct(self, ptr, first_segment)
    ParsedPointer::List(ptr) => Decoder::decode_list(self, ptr, first_segment)
    _ => raise CapnpError::InvalidPointerKind(pointer_word & 0x3)
  }
}

///|
pub fn Decoder::decode_struct(
  self : Decoder,
  ptr : StructPointer,
  segment : Segment,
) -> CapValue raise CapnpError {
  let ptr_offset_words = ptr.offset
  let ptr_offset_bytes = ptr_offset_words * 8
  let data_start = 8 + ptr_offset_bytes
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
        pointers.push(Decoder::decode_struct(self, sptr, segment))
      ParsedPointer::List(lptr) =>
        pointers.push(Decoder::decode_list(self, lptr, segment))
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
) -> CapValue raise CapnpError {
  let ptr_offset_words = ptr.offset
  let ptr_offset_bytes = ptr_offset_words * 8
  let data_start = 8 + ptr_offset_bytes
  match ptr.element_size {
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
    _ => raise CapnpError::Message("List element type not yet implemented")
  }
}
