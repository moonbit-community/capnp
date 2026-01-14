///|
pub struct MessageBuilder {
  segment : BuilderSegment
}

///|
pub struct StructBuilder {
  builder : MessageBuilder
  data_start_word : Int
  data_words : Int
  ptr_start_word : Int
  ptr_words : Int
}

///|
pub struct ListBuilder {
  builder : MessageBuilder
  element_kind : ListElementKind
  length : Int
  data_start_word : Int
  data_start_byte : Int
  element_size_bytes : Int
  struct_data_words : Int
  struct_ptr_words : Int
}

///|
struct BuilderSegment {
  data : Array[Byte]
  mut next_word : Int
}

///|
pub fn MessageBuilder::new() -> MessageBuilder {
  let data : Array[Byte] = []
  for _i = 0; _i < 8; _i = _i + 1 {
    data.push(0)
  }
  MessageBuilder::{ segment: BuilderSegment::{ data, next_word: 1 } }
}

///|
pub fn MessageBuilder::init_root_struct(
  self : MessageBuilder,
  data_words : Int,
  ptr_words : Int,
) -> StructBuilder {
  let start_word = MessageBuilder::alloc_words(self, data_words + ptr_words)
  let offset = start_word - 1
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageBuilder::write_word(self, 0, pointer)
  StructBuilder::{
    builder: self,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn MessageBuilder::init_root_list(
  self : MessageBuilder,
  kind : ListElementKind,
  length : Int,
) -> ListBuilder raise CapnpError {
  MessageBuilder::init_list_at(self, 0, kind, length)
}

///|
pub fn MessageBuilder::to_message(self : MessageBuilder) -> Message {
  let bytes = Bytes::from_array(self.segment.data)
  let segment = Segment::{ id: 0, data: bytes[0:bytes.length()] }
  Message::{ segments: [segment] }
}

///|
pub fn MessageBuilder::to_bytes(self : MessageBuilder) -> Bytes {
  Message::encode(MessageBuilder::to_message(self))
}

///|
pub fn StructBuilder::set_bool(
  self : StructBuilder,
  bit_offset : Int,
  value : Bool,
) -> Unit raise CapnpError {
  let bit_limit = self.data_words * 64
  if bit_offset < 0 || bit_offset >= bit_limit {
    raise CapnpError::InvalidData("Bool offset out of range")
  }
  let byte_offset = bit_offset / 8
  let bit = bit_offset % 8
  let base = self.data_start_word * 8
  let data_index = base + byte_offset
  let current = self.builder.segment.data[data_index].to_uint64().to_uint()
  let mask = (1 << bit).reinterpret_as_uint()
  let updated = if value { current | mask } else { current & mask.lnot() }
  self.builder.segment.data[data_index] = (updated & 0xff).to_uint64().to_byte()
}

///|
pub fn StructBuilder::set_int8(
  self : StructBuilder,
  byte_offset : Int,
  value : Int,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 1)
  let base = self.data_start_word * 8
  write_i8_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_uint8(
  self : StructBuilder,
  byte_offset : Int,
  value : Byte,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 1)
  let base = self.data_start_word * 8
  write_u8_le(self.builder.segment.data, base + byte_offset, value.to_uint())
}

///|
pub fn StructBuilder::set_int16(
  self : StructBuilder,
  byte_offset : Int,
  value : Int16,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 2)
  let base = self.data_start_word * 8
  write_i16_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_uint16(
  self : StructBuilder,
  byte_offset : Int,
  value : UInt16,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 2)
  let base = self.data_start_word * 8
  write_u16_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_int32(
  self : StructBuilder,
  byte_offset : Int,
  value : Int,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_i32_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_uint32(
  self : StructBuilder,
  byte_offset : Int,
  value : UInt,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_u32_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_int64(
  self : StructBuilder,
  byte_offset : Int,
  value : Int64,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_i64_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_uint64(
  self : StructBuilder,
  byte_offset : Int,
  value : UInt64,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_u64_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_float32(
  self : StructBuilder,
  byte_offset : Int,
  value : Float,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_f32_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_float64(
  self : StructBuilder,
  byte_offset : Int,
  value : Double,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_f64_le(self.builder.segment.data, base + byte_offset, value)
}

///|
pub fn StructBuilder::set_null(
  self : StructBuilder,
  index : Int,
) -> Unit raise CapnpError {
  set_pointer_word(self, index, 0)
}

///|
pub fn StructBuilder::init_struct(
  self : StructBuilder,
  index : Int,
  data_words : Int,
  ptr_words : Int,
) -> StructBuilder raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  let start_word = MessageBuilder::alloc_words(
    self.builder,
    data_words + ptr_words,
  )
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageBuilder::write_word(self.builder, pointer_word_index, pointer)
  StructBuilder::{
    builder: self.builder,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn StructBuilder::init_list(
  self : StructBuilder,
  index : Int,
  kind : ListElementKind,
  length : Int,
) -> ListBuilder raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  MessageBuilder::init_list_at(self.builder, pointer_word_index, kind, length)
}

///|
pub fn StructBuilder::init_composite_list(
  self : StructBuilder,
  index : Int,
  element_count : Int,
  data_words : Int,
  ptr_words : Int,
) -> ListBuilder raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  MessageBuilder::init_composite_list_at(
    self.builder,
    pointer_word_index,
    element_count,
    data_words,
    ptr_words,
  )
}

///|
pub fn StructBuilder::set_text(
  self : StructBuilder,
  index : Int,
  text : String,
) -> Unit raise CapnpError {
  let bytes = @encoding/utf8.encode(text)
  let list = StructBuilder::init_list(
    self,
    index,
    ListElementKind::Byte1,
    bytes.length() + 1,
  )
  for i = 0; i < bytes.length(); i = i + 1 {
    ListBuilder::set_uint8(list, i, bytes[i])
  }
  ListBuilder::set_uint8(list, bytes.length(), 0)
}

///|
pub fn StructBuilder::set_data(
  self : StructBuilder,
  index : Int,
  data : BytesView,
) -> Unit raise CapnpError {
  let list = StructBuilder::init_list(
    self,
    index,
    ListElementKind::Byte1,
    data.length(),
  )
  for i = 0; i < data.length(); i = i + 1 {
    ListBuilder::set_uint8(list, i, data[i])
  }
}

///|
pub fn ListBuilder::length(self : ListBuilder) -> Int {
  self.length
}

///|
pub fn ListBuilder::element_kind(self : ListBuilder) -> ListElementKind {
  self.element_kind
}

///|
pub fn ListBuilder::set_bool(
  self : ListBuilder,
  index : Int,
  value : Bool,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Bit1)
  ensure_list_index(self, index)
  let bit_offset = index
  let byte_offset = self.data_start_byte + bit_offset / 8
  let bit = bit_offset % 8
  let current = self.builder.segment.data[byte_offset].to_uint64().to_uint()
  let mask = (1 << bit).reinterpret_as_uint()
  let updated = if value { current | mask } else { current & mask.lnot() }
  self.builder.segment.data[byte_offset] = (updated & 0xff)
    .to_uint64()
    .to_byte()
}

///|
pub fn ListBuilder::set_int8(
  self : ListBuilder,
  index : Int,
  value : Int,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte1)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index
  write_i8_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_uint8(
  self : ListBuilder,
  index : Int,
  value : Byte,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte1)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index
  write_u8_le(self.builder.segment.data, offset, value.to_uint())
}

///|
pub fn ListBuilder::set_int16(
  self : ListBuilder,
  index : Int,
  value : Int16,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte2)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  write_i16_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_uint16(
  self : ListBuilder,
  index : Int,
  value : UInt16,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte2)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  write_u16_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_int32(
  self : ListBuilder,
  index : Int,
  value : Int,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_i32_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_uint32(
  self : ListBuilder,
  index : Int,
  value : UInt,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_u32_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_int64(
  self : ListBuilder,
  index : Int,
  value : Int64,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_i64_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_uint64(
  self : ListBuilder,
  index : Int,
  value : UInt64,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_u64_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_float32(
  self : ListBuilder,
  index : Int,
  value : Float,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_f32_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_float64(
  self : ListBuilder,
  index : Int,
  value : Double,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_f64_le(self.builder.segment.data, offset, value)
}

///|
pub fn ListBuilder::set_null(
  self : ListBuilder,
  index : Int,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageBuilder::write_word(self.builder, self.data_start_word + index, 0)
}

///|
pub fn ListBuilder::init_struct(
  self : ListBuilder,
  index : Int,
  data_words : Int,
  ptr_words : Int,
) -> StructBuilder raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  let pointer_word_index = self.data_start_word + index
  let start_word = MessageBuilder::alloc_words(
    self.builder,
    data_words + ptr_words,
  )
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageBuilder::write_word(self.builder, pointer_word_index, pointer)
  StructBuilder::{
    builder: self.builder,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn ListBuilder::init_list(
  self : ListBuilder,
  index : Int,
  kind : ListElementKind,
  length : Int,
) -> ListBuilder raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageBuilder::init_list_at(
    self.builder,
    self.data_start_word + index,
    kind,
    length,
  )
}

///|
pub fn ListBuilder::init_composite_list(
  self : ListBuilder,
  index : Int,
  element_count : Int,
  data_words : Int,
  ptr_words : Int,
) -> ListBuilder raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageBuilder::init_composite_list_at(
    self.builder,
    self.data_start_word + index,
    element_count,
    data_words,
    ptr_words,
  )
}

///|
pub fn ListBuilder::set_text(
  self : ListBuilder,
  index : Int,
  text : String,
) -> Unit raise CapnpError {
  let bytes = @encoding/utf8.encode(text)
  let list = ListBuilder::init_list(
    self,
    index,
    ListElementKind::Byte1,
    bytes.length() + 1,
  )
  for i = 0; i < bytes.length(); i = i + 1 {
    ListBuilder::set_uint8(list, i, bytes[i])
  }
  ListBuilder::set_uint8(list, bytes.length(), 0)
}

///|
pub fn ListBuilder::set_data(
  self : ListBuilder,
  index : Int,
  data : BytesView,
) -> Unit raise CapnpError {
  let list = ListBuilder::init_list(
    self,
    index,
    ListElementKind::Byte1,
    data.length(),
  )
  for i = 0; i < data.length(); i = i + 1 {
    ListBuilder::set_uint8(list, i, data[i])
  }
}

///|
pub fn ListBuilder::struct_at(
  self : ListBuilder,
  index : Int,
) -> StructBuilder raise CapnpError {
  if self.element_kind != ListElementKind::Composite {
    raise CapnpError::InvalidList("Expected composite list")
  }
  ensure_list_index(self, index)
  let element_words = self.struct_data_words + self.struct_ptr_words
  let element_word = self.data_start_word + index * element_words
  StructBuilder::{
    builder: self.builder,
    data_start_word: element_word,
    data_words: self.struct_data_words,
    ptr_start_word: element_word + self.struct_data_words,
    ptr_words: self.struct_ptr_words,
  }
}

///|
fn MessageBuilder::alloc_words(self : MessageBuilder, count : Int) -> Int {
  let start = self.segment.next_word
  self.segment.next_word = self.segment.next_word + count
  let needed = self.segment.next_word * 8
  while self.segment.data.length() < needed {
    self.segment.data.push(0)
  }
  start
}

///|
fn MessageBuilder::write_word(
  self : MessageBuilder,
  word_index : Int,
  word : UInt64,
) -> Unit {
  let offset = word_index * 8
  write_u64_le(self.segment.data, offset, word)
}

///|
fn MessageBuilder::init_list_at(
  self : MessageBuilder,
  pointer_word_index : Int,
  kind : ListElementKind,
  length : Int,
) -> ListBuilder raise CapnpError {
  if length < 0 {
    raise CapnpError::InvalidData("Negative list length")
  }
  match kind {
    ListElementKind::Composite =>
      raise CapnpError::InvalidList("Use init_composite_list for composite")
    ListElementKind::Void => {
      let pointer = encode_list_pointer(0, kind, length.to_uint64().to_uint())
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: pointer_word_index + 1,
        data_start_byte: (pointer_word_index + 1) * 8,
        element_size_bytes: 0,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Bit1 => {
      let byte_count = (length + 7) / 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 1,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte1 => {
      let word_count = (length + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 1,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte2 => {
      let byte_count = length * 2
      let word_count = (byte_count + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 2,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte4 => {
      let byte_count = length * 4
      let word_count = (byte_count + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 4,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte8 => {
      let byte_count = length * 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Pointer => {
      let byte_count = length * 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageBuilder::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageBuilder::write_word(self, pointer_word_index, pointer)
      ListBuilder::{
        builder: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        element_size_bytes: 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
  }
}

///|
fn MessageBuilder::init_composite_list_at(
  self : MessageBuilder,
  pointer_word_index : Int,
  element_count : Int,
  data_words : Int,
  ptr_words : Int,
) -> ListBuilder raise CapnpError {
  if element_count < 0 {
    raise CapnpError::InvalidList("Negative composite list length")
  }
  let element_words = data_words + ptr_words
  let total_words = 1 + element_count * element_words
  let start_word = MessageBuilder::alloc_words(self, total_words)
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_list_pointer(
    offset,
    ListElementKind::Composite,
    total_words.to_uint64().to_uint(),
  )
  MessageBuilder::write_word(self, pointer_word_index, pointer)
  let tag = encode_struct_pointer(
    element_count,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageBuilder::write_word(self, start_word, tag)
  ListBuilder::{
    builder: self,
    element_kind: ListElementKind::Composite,
    length: element_count,
    data_start_word: start_word + 1,
    data_start_byte: (start_word + 1) * 8,
    element_size_bytes: element_words * 8,
    struct_data_words: data_words,
    struct_ptr_words: ptr_words,
  }
}

///|
fn pointer_index(builder : StructBuilder, index : Int) -> Int raise CapnpError {
  if index < 0 || index >= builder.ptr_words {
    raise CapnpError::InvalidPointer("Pointer index out of range")
  }
  builder.ptr_start_word + index
}

///|
fn set_pointer_word(
  builder : StructBuilder,
  index : Int,
  word : UInt64,
) -> Unit raise CapnpError {
  let pointer_word_index = pointer_index(builder, index)
  MessageBuilder::write_word(builder.builder, pointer_word_index, word)
}

///|
fn check_struct_bounds(
  builder : StructBuilder,
  offset : Int,
  size : Int,
) -> Unit raise CapnpError {
  let limit = builder.data_words * 8
  if offset < 0 || offset + size > limit {
    raise CapnpError::InvalidData("Struct data offset out of range")
  }
}

///|
fn ensure_list_index(
  reader : ListBuilder,
  index : Int,
) -> Unit raise CapnpError {
  if index < 0 || index >= reader.length {
    raise CapnpError::InvalidList("List index out of range")
  }
}

///|
fn ensure_list_kind(
  reader : ListBuilder,
  expected : ListElementKind,
) -> Unit raise CapnpError {
  if reader.element_kind != expected {
    raise CapnpError::InvalidList(
      "Expected list kind \{expected}, got \{reader.element_kind}",
    )
  }
}
