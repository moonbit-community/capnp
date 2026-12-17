///|
struct MessageWriter {
  segment : WriterSegment
}

///|
struct StructWriter {
  writer : MessageWriter
  data_start_word : Int32
  data_words : Int32
  ptr_start_word : Int32
  ptr_words : Int32
}

///|
struct ListWriter {
  writer : MessageWriter
  element_kind : ListElementKind
  length : Int32
  data_start_word : Int32
  data_start_byte : Int32
  struct_data_words : Int32
  struct_ptr_words : Int32
}

///|
priv struct WriterSegment {
  mut data : FixedArray[Byte]
  mut next_word : Int32
}

///|
pub fn MessageWriter::new() -> MessageWriter {
  let data = FixedArray::make(8, (0 : Byte))
  MessageWriter::{ segment: WriterSegment::{ data, next_word: 1, }, }
}

///|
pub fn MessageWriter::init_root_struct(
  self : MessageWriter,
  data_words : Int32,
  ptr_words : Int32,
) -> StructWriter {
  let start_word = MessageWriter::alloc_words(self, data_words + ptr_words)
  let offset = start_word - 1
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageWriter::write_word(self, 0, pointer)
  StructWriter::{
    writer: self,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn MessageWriter::init_root_list(
  self : MessageWriter,
  kind : ListElementKind,
  length : Int32,
) -> ListWriter raise CapnpError {
  MessageWriter::init_list_at(self, 0, kind, length)
}

///|
fn MessageWriter::to_message(self : MessageWriter) -> Message {
  let byte_len = self.segment.next_word * 8
  let bytes = Bytes::from_array(self.segment.data[:byte_len])
  let segment = Segment::{ data: bytes[:], }
  Message::from_segments([segment])
}

///|
pub fn MessageWriter::to_bytes(self : MessageWriter) -> Bytes {
  Message::encode(MessageWriter::to_message(self))
}

///|
pub fn[T : IOWriter] MessageWriter::write_to(
  self : MessageWriter,
  writer : T,
) -> Unit raise {
  Message::write_to(MessageWriter::to_message(self), writer)
}

///|
pub fn StructWriter::set_bool(
  self : StructWriter,
  bit_offset : Int32,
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
  let current = self.writer.segment.data[data_index].to_uint64().to_uint()
  let mask = (1 << bit).reinterpret_as_uint()
  let updated = if value { current | mask } else { current & mask.lnot() }
  self.writer.segment.data[data_index] = (updated & 0xff).to_uint64().to_byte()
}

///|
pub fn StructWriter::set_int8(
  self : StructWriter,
  byte_offset : Int32,
  value : Int32,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 1)
  let base = self.data_start_word * 8
  write_i8_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_uint8(
  self : StructWriter,
  byte_offset : Int32,
  value : Byte,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 1)
  let base = self.data_start_word * 8
  write_u8_le(self.writer.segment.data, base + byte_offset, value.to_uint())
}

///|
pub fn StructWriter::set_int16(
  self : StructWriter,
  byte_offset : Int32,
  value : Int16,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 2)
  let base = self.data_start_word * 8
  write_i16_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_uint16(
  self : StructWriter,
  byte_offset : Int32,
  value : UInt16,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 2)
  let base = self.data_start_word * 8
  write_u16_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_int32(
  self : StructWriter,
  byte_offset : Int32,
  value : Int32,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_i32_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_uint32(
  self : StructWriter,
  byte_offset : Int32,
  value : UInt32,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_u32_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_int64(
  self : StructWriter,
  byte_offset : Int32,
  value : Int64,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_i64_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_uint64(
  self : StructWriter,
  byte_offset : Int32,
  value : UInt64,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_u64_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_float32(
  self : StructWriter,
  byte_offset : Int32,
  value : Float,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 4)
  let base = self.data_start_word * 8
  write_f32_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_float64(
  self : StructWriter,
  byte_offset : Int32,
  value : Double,
) -> Unit raise CapnpError {
  check_struct_bounds(self, byte_offset, 8)
  let base = self.data_start_word * 8
  write_f64_le(self.writer.segment.data, base + byte_offset, value)
}

///|
pub fn StructWriter::set_null(
  self : StructWriter,
  index : Int32,
) -> Unit raise CapnpError {
  set_pointer_word(self, index, 0)
}

///|
pub fn StructWriter::init_struct(
  self : StructWriter,
  index : Int32,
  data_words : Int32,
  ptr_words : Int32,
) -> StructWriter raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  let start_word = MessageWriter::alloc_words(
    self.writer,
    data_words + ptr_words,
  )
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageWriter::write_word(self.writer, pointer_word_index, pointer)
  StructWriter::{
    writer: self.writer,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn StructWriter::init_list(
  self : StructWriter,
  index : Int32,
  kind : ListElementKind,
  length : Int32,
) -> ListWriter raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  MessageWriter::init_list_at(self.writer, pointer_word_index, kind, length)
}

///|
pub fn StructWriter::init_composite_list(
  self : StructWriter,
  index : Int32,
  element_count : Int32,
  data_words : Int32,
  ptr_words : Int32,
) -> ListWriter raise CapnpError {
  let pointer_word_index = pointer_index(self, index)
  MessageWriter::init_composite_list_at(
    self.writer,
    pointer_word_index,
    element_count,
    data_words,
    ptr_words,
  )
}

///|
pub fn StructWriter::set_text(
  self : StructWriter,
  index : Int32,
  text : String,
) -> Unit raise CapnpError {
  let bytes = @utf8.encode(text)
  let list = StructWriter::init_list(
    self,
    index,
    ListElementKind::Byte1,
    bytes.length() + 1,
  )
  for i = 0; i < bytes.length(); i = i + 1 {
    ListWriter::set_uint8(list, i, bytes[i])
  }
  ListWriter::set_uint8(list, bytes.length(), 0)
}

///|
pub fn StructWriter::set_data(
  self : StructWriter,
  index : Int32,
  data : BytesView,
) -> Unit raise CapnpError {
  let list = StructWriter::init_list(
    self,
    index,
    ListElementKind::Byte1,
    data.length(),
  )
  for i = 0; i < data.length(); i = i + 1 {
    ListWriter::set_uint8(list, i, data[i])
  }
}

///|
pub fn ListWriter::length(self : ListWriter) -> Int32 {
  self.length
}

///|
pub fn ListWriter::element_kind(self : ListWriter) -> ListElementKind {
  self.element_kind
}

///|
pub fn ListWriter::set_bool(
  self : ListWriter,
  index : Int32,
  value : Bool,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Bit1)
  ensure_list_index(self, index)
  let bit_offset = index
  let byte_offset = self.data_start_byte + bit_offset / 8
  let bit = bit_offset % 8
  let current = self.writer.segment.data[byte_offset].to_uint64().to_uint()
  let mask = (1 << bit).reinterpret_as_uint()
  let updated = if value { current | mask } else { current & mask.lnot() }
  self.writer.segment.data[byte_offset] = (updated & 0xff).to_uint64().to_byte()
}

///|
pub fn ListWriter::set_int8(
  self : ListWriter,
  index : Int32,
  value : Int32,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte1)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index
  write_i8_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_uint8(
  self : ListWriter,
  index : Int32,
  value : Byte,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte1)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index
  write_u8_le(self.writer.segment.data, offset, value.to_uint())
}

///|
pub fn ListWriter::set_int16(
  self : ListWriter,
  index : Int32,
  value : Int16,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte2)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  write_i16_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_uint16(
  self : ListWriter,
  index : Int32,
  value : UInt16,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte2)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  write_u16_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_int32(
  self : ListWriter,
  index : Int32,
  value : Int32,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_i32_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_uint32(
  self : ListWriter,
  index : Int32,
  value : UInt32,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_u32_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_int64(
  self : ListWriter,
  index : Int32,
  value : Int64,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_i64_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_uint64(
  self : ListWriter,
  index : Int32,
  value : UInt64,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_u64_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_float32(
  self : ListWriter,
  index : Int32,
  value : Float,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte4)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  write_f32_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_float64(
  self : ListWriter,
  index : Int32,
  value : Double,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Byte8)
  ensure_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  write_f64_le(self.writer.segment.data, offset, value)
}

///|
pub fn ListWriter::set_null(
  self : ListWriter,
  index : Int32,
) -> Unit raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageWriter::write_word(self.writer, self.data_start_word + index, 0)
}

///|
pub fn ListWriter::init_struct(
  self : ListWriter,
  index : Int32,
  data_words : Int32,
  ptr_words : Int32,
) -> StructWriter raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  let pointer_word_index = self.data_start_word + index
  let start_word = MessageWriter::alloc_words(
    self.writer,
    data_words + ptr_words,
  )
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_struct_pointer(
    offset,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageWriter::write_word(self.writer, pointer_word_index, pointer)
  StructWriter::{
    writer: self.writer,
    data_start_word: start_word,
    data_words,
    ptr_start_word: start_word + data_words,
    ptr_words,
  }
}

///|
pub fn ListWriter::init_list(
  self : ListWriter,
  index : Int32,
  kind : ListElementKind,
  length : Int32,
) -> ListWriter raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageWriter::init_list_at(
    self.writer,
    self.data_start_word + index,
    kind,
    length,
  )
}

///|
pub fn ListWriter::init_composite_list(
  self : ListWriter,
  index : Int32,
  element_count : Int32,
  data_words : Int32,
  ptr_words : Int32,
) -> ListWriter raise CapnpError {
  ensure_list_kind(self, ListElementKind::Pointer)
  ensure_list_index(self, index)
  MessageWriter::init_composite_list_at(
    self.writer,
    self.data_start_word + index,
    element_count,
    data_words,
    ptr_words,
  )
}

///|
pub fn ListWriter::set_text(
  self : ListWriter,
  index : Int32,
  text : String,
) -> Unit raise CapnpError {
  let bytes = @utf8.encode(text)
  let list = ListWriter::init_list(
    self,
    index,
    ListElementKind::Byte1,
    bytes.length() + 1,
  )
  for i = 0; i < bytes.length(); i = i + 1 {
    ListWriter::set_uint8(list, i, bytes[i])
  }
  ListWriter::set_uint8(list, bytes.length(), 0)
}

///|
pub fn ListWriter::set_data(
  self : ListWriter,
  index : Int32,
  data : BytesView,
) -> Unit raise CapnpError {
  let list = ListWriter::init_list(
    self,
    index,
    ListElementKind::Byte1,
    data.length(),
  )
  for i = 0; i < data.length(); i = i + 1 {
    ListWriter::set_uint8(list, i, data[i])
  }
}

///|
pub fn ListWriter::struct_at(
  self : ListWriter,
  index : Int32,
) -> StructWriter raise CapnpError {
  if self.element_kind != ListElementKind::Composite {
    raise CapnpError::InvalidList("Expected composite list")
  }
  ensure_list_index(self, index)
  let element_words = self.struct_data_words + self.struct_ptr_words
  let element_word = self.data_start_word + index * element_words
  StructWriter::{
    writer: self.writer,
    data_start_word: element_word,
    data_words: self.struct_data_words,
    ptr_start_word: element_word + self.struct_data_words,
    ptr_words: self.struct_ptr_words,
  }
}

///|
fn MessageWriter::alloc_words(self : MessageWriter, count : Int32) -> Int32 {
  let start = self.segment.next_word
  self.segment.next_word = self.segment.next_word + count
  let needed = self.segment.next_word * 8
  ensure_capacity(self.segment, needed)
  start
}

///|
fn MessageWriter::write_word(
  self : MessageWriter,
  word_index : Int32,
  word : UInt64,
) -> Unit {
  let offset = word_index * 8
  write_u64_le(self.segment.data, offset, word)
}

///|
fn ensure_capacity(segment : WriterSegment, needed : Int32) -> Unit {
  if needed <= segment.data.length() {
    return
  }
  let mut new_len = segment.data.length()
  if new_len <= 0 {
    new_len = 1
  }
  while new_len < needed {
    new_len = new_len * 2
  }
  let new_data = FixedArray::make(new_len, (0 : Byte))
  segment.data.blit_to(new_data, len=segment.data.length())
  segment.data = new_data
}

///|
fn MessageWriter::init_list_at(
  self : MessageWriter,
  pointer_word_index : Int32,
  kind : ListElementKind,
  length : Int32,
) -> ListWriter raise CapnpError {
  if length < 0 {
    raise CapnpError::InvalidData("Negative list length")
  }
  match kind {
    ListElementKind::Composite =>
      raise CapnpError::InvalidList("Use init_composite_list for composite")
    ListElementKind::Void => {
      let pointer = encode_list_pointer(0, kind, length.to_uint64().to_uint())
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: pointer_word_index + 1,
        data_start_byte: (pointer_word_index + 1) * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Bit1 => {
      let byte_count = (length + 7) / 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte1 => {
      let word_count = (length + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte2 => {
      let byte_count = length * 2
      let word_count = (byte_count + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte4 => {
      let byte_count = length * 4
      let word_count = (byte_count + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte8 => {
      let byte_count = length * 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Pointer => {
      let byte_count = length * 8
      let word_count = (byte_count + 7) / 8
      let start_word = MessageWriter::alloc_words(self, word_count)
      let offset = start_word - (pointer_word_index + 1)
      let pointer = encode_list_pointer(
        offset,
        kind,
        length.to_uint64().to_uint(),
      )
      MessageWriter::write_word(self, pointer_word_index, pointer)
      ListWriter::{
        writer: self,
        element_kind: kind,
        length,
        data_start_word: start_word,
        data_start_byte: start_word * 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
  }
}

///|
fn MessageWriter::init_composite_list_at(
  self : MessageWriter,
  pointer_word_index : Int32,
  element_count : Int32,
  data_words : Int32,
  ptr_words : Int32,
) -> ListWriter raise CapnpError {
  if element_count < 0 {
    raise CapnpError::InvalidList("Negative composite list length")
  }
  let element_words = data_words + ptr_words
  let payload_words = element_count * element_words
  let total_words = 1 + payload_words
  let start_word = MessageWriter::alloc_words(self, total_words)
  let offset = start_word - (pointer_word_index + 1)
  let pointer = encode_list_pointer(
    offset,
    ListElementKind::Composite,
    payload_words.to_uint64().to_uint(),
  )
  MessageWriter::write_word(self, pointer_word_index, pointer)
  // Inline composite tags carry the element count, not a pointer offset.
  let tag = encode_struct_word(
    element_count,
    data_words.to_uint16(),
    ptr_words.to_uint16(),
  )
  MessageWriter::write_word(self, start_word, tag)
  ListWriter::{
    writer: self,
    element_kind: ListElementKind::Composite,
    length: element_count,
    data_start_word: start_word + 1,
    data_start_byte: (start_word + 1) * 8,
    struct_data_words: data_words,
    struct_ptr_words: ptr_words,
  }
}

///|
fn pointer_index(
  writer : StructWriter,
  index : Int32,
) -> Int32 raise CapnpError {
  if index < 0 || index >= writer.ptr_words {
    raise CapnpError::InvalidPointer("Pointer index out of range")
  }
  writer.ptr_start_word + index
}

///|
fn set_pointer_word(
  writer : StructWriter,
  index : Int32,
  word : UInt64,
) -> Unit raise CapnpError {
  let pointer_word_index = pointer_index(writer, index)
  MessageWriter::write_word(writer.writer, pointer_word_index, word)
}

///|
fn check_struct_bounds(
  writer : StructWriter,
  offset : Int32,
  size : Int32,
) -> Unit raise CapnpError {
  let limit = writer.data_words * 8
  if offset < 0 || offset + size > limit {
    raise CapnpError::InvalidData("Struct data offset out of range")
  }
}

///|
fn ensure_list_index(
  reader : ListWriter,
  index : Int32,
) -> Unit raise CapnpError {
  if index < 0 || index >= reader.length {
    raise CapnpError::InvalidList("List index out of range")
  }
}

///|
fn ensure_list_kind(
  reader : ListWriter,
  expected : ListElementKind,
) -> Unit raise CapnpError {
  if reader.element_kind != expected {
    raise CapnpError::InvalidList(
      "Expected list kind \{Repr(expected)}, got \{Repr(reader.element_kind)}",
    )
  }
}
