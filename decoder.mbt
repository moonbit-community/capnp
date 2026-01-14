///|
const DEFAULT_TRAVERSAL_LIMIT_WORDS : Int = 64 * 1024 * 1024

///|
pub struct Reader {
  message : Message
  traversal_limit : Int
  mut traversed : Int
}

///|
pub enum Pointer {
  Null
  Struct(StructReader)
  List(ListReader)
  Capability(UInt)
}

///|
pub struct StructReader {
  reader : Reader
  segment : Segment
  data : BytesView
  ptr_start_word : Int
  ptr_count : Int
}

///|
pub struct ListReader {
  reader : Reader
  segment : Segment
  element_kind : ListElementKind
  length : Int
  data_start_word : Int
  data_start_byte : Int
  element_size_bytes : Int
  struct_data_words : Int
  struct_ptr_words : Int
}

///|
pub fn Reader::new(
  message : Message,
  traversal_limit? : Int = DEFAULT_TRAVERSAL_LIMIT_WORDS,
) -> Reader {
  Reader::{ message, traversal_limit, traversed: 0 }
}

///|
pub fn Reader::from_bytes(
  data : BytesView,
  traversal_limit? : Int = DEFAULT_TRAVERSAL_LIMIT_WORDS,
) -> Reader raise CapnpError {
  Reader::new(Message::parse(data), traversal_limit~)
}

///|
pub fn Reader::root(self : Reader) -> Pointer raise CapnpError {
  if self.message.segments.length() == 0 {
    raise CapnpError::Message("Message has no segments")
  }
  let first_segment = self.message.segments[0]
  Reader::read_pointer_at(self, first_segment, 0)
}

///|
pub fn Pointer::as_struct(self : Pointer) -> StructReader raise CapnpError {
  match self {
    Pointer::Struct(value) => value
    Pointer::Null =>
      raise CapnpError::InvalidPointer("Expected struct pointer, got null")
    _ => raise CapnpError::InvalidPointer("Expected struct pointer")
  }
}

///|
pub fn Pointer::as_list(self : Pointer) -> ListReader raise CapnpError {
  match self {
    Pointer::List(value) => value
    Pointer::Null =>
      raise CapnpError::InvalidPointer("Expected list pointer, got null")
    _ => raise CapnpError::InvalidPointer("Expected list pointer")
  }
}

///|
pub fn StructReader::data_size_bytes(self : StructReader) -> Int {
  self.data.length()
}

///|
pub fn StructReader::ptr_count(self : StructReader) -> Int {
  self.ptr_count
}

///|
pub fn StructReader::read_bool(
  self : StructReader,
  bit_offset : Int,
) -> Bool raise CapnpError {
  let bit_limit = self.data.length() * 8
  if bit_offset < 0 || bit_offset >= bit_limit {
    raise CapnpError::PointerOutOfBounds(bit_offset, bit_limit)
  }
  read_bool(self.data, bit_offset)
}

///|
pub fn StructReader::read_int8(
  self : StructReader,
  byte_offset : Int,
) -> Int raise CapnpError {
  check_struct_range(self, byte_offset, 1)
  read_int8(self.data, byte_offset).to_int()
}

///|
pub fn StructReader::read_uint8(
  self : StructReader,
  byte_offset : Int,
) -> Byte raise CapnpError {
  check_struct_range(self, byte_offset, 1)
  read_uint8(self.data, byte_offset)
}

///|
pub fn StructReader::read_int16(
  self : StructReader,
  byte_offset : Int,
) -> Int16 raise CapnpError {
  check_struct_range(self, byte_offset, 2)
  read_int16(self.data, byte_offset)
}

///|
pub fn StructReader::read_uint16(
  self : StructReader,
  byte_offset : Int,
) -> UInt16 raise CapnpError {
  check_struct_range(self, byte_offset, 2)
  read_uint16(self.data, byte_offset)
}

///|
pub fn StructReader::read_int32(
  self : StructReader,
  byte_offset : Int,
) -> Int raise CapnpError {
  check_struct_range(self, byte_offset, 4)
  read_int32(self.data, byte_offset)
}

///|
pub fn StructReader::read_uint32(
  self : StructReader,
  byte_offset : Int,
) -> UInt raise CapnpError {
  check_struct_range(self, byte_offset, 4)
  read_uint32(self.data, byte_offset)
}

///|
pub fn StructReader::read_int64(
  self : StructReader,
  byte_offset : Int,
) -> Int64 raise CapnpError {
  check_struct_range(self, byte_offset, 8)
  read_int64(self.data, byte_offset)
}

///|
pub fn StructReader::read_uint64(
  self : StructReader,
  byte_offset : Int,
) -> UInt64 raise CapnpError {
  check_struct_range(self, byte_offset, 8)
  read_uint64(self.data, byte_offset)
}

///|
pub fn StructReader::read_float32(
  self : StructReader,
  byte_offset : Int,
) -> Float raise CapnpError {
  check_struct_range(self, byte_offset, 4)
  read_float32(self.data, byte_offset)
}

///|
pub fn StructReader::read_float64(
  self : StructReader,
  byte_offset : Int,
) -> Double raise CapnpError {
  check_struct_range(self, byte_offset, 8)
  read_float64(self.data, byte_offset)
}

///|
pub fn StructReader::read_pointer(
  self : StructReader,
  index : Int,
) -> Pointer raise CapnpError {
  if index < 0 || index >= self.ptr_count {
    raise CapnpError::InvalidPointer("Pointer index out of range")
  }
  let word_index = self.ptr_start_word + index
  Reader::read_pointer_at(self.reader, self.segment, word_index)
}

///|
pub fn StructReader::read_list(
  self : StructReader,
  index : Int,
) -> ListReader raise CapnpError {
  StructReader::read_pointer(self, index).as_list()
}

///|
pub fn StructReader::read_text(
  self : StructReader,
  index : Int,
) -> String raise CapnpError {
  match StructReader::read_pointer(self, index) {
    Pointer::Null => ""
    Pointer::List(list) => ListReader::to_text(list)
    _ => raise CapnpError::InvalidPointer("Expected text pointer")
  }
}

///|
pub fn StructReader::read_data(
  self : StructReader,
  index : Int,
) -> Bytes raise CapnpError {
  match StructReader::read_pointer(self, index) {
    Pointer::Null => Bytes::from_array([])
    Pointer::List(list) => ListReader::to_bytes(list)
    _ => raise CapnpError::InvalidPointer("Expected data pointer")
  }
}

///|
pub fn ListReader::length(self : ListReader) -> Int {
  self.length
}

///|
pub fn ListReader::element_kind(self : ListReader) -> ListElementKind {
  self.element_kind
}

///|
pub fn ListReader::get_bool(
  self : ListReader,
  index : Int,
) -> Bool raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Bit1)
  ensure_reader_list_index(self, index)
  let bit_offset = index
  let byte_offset = self.data_start_byte + bit_offset / 8
  let bit = bit_offset % 8
  let byte = self.segment.data[byte_offset]
  ((byte >> bit) & 1) != 0
}

///|
pub fn ListReader::get_int8(
  self : ListReader,
  index : Int,
) -> Int raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte1)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index
  read_int8(self.segment.data, offset).to_int()
}

///|
pub fn ListReader::get_uint8(
  self : ListReader,
  index : Int,
) -> Byte raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte1)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index
  read_uint8(self.segment.data, offset)
}

///|
pub fn ListReader::get_int16(
  self : ListReader,
  index : Int,
) -> Int16 raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte2)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  read_int16(self.segment.data, offset)
}

///|
pub fn ListReader::get_uint16(
  self : ListReader,
  index : Int,
) -> UInt16 raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte2)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 2
  read_uint16(self.segment.data, offset)
}

///|
pub fn ListReader::get_int32(
  self : ListReader,
  index : Int,
) -> Int raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte4)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  read_int32(self.segment.data, offset)
}

///|
pub fn ListReader::get_uint32(
  self : ListReader,
  index : Int,
) -> UInt raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte4)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  read_uint32(self.segment.data, offset)
}

///|
pub fn ListReader::get_int64(
  self : ListReader,
  index : Int,
) -> Int64 raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte8)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  read_int64(self.segment.data, offset)
}

///|
pub fn ListReader::get_uint64(
  self : ListReader,
  index : Int,
) -> UInt64 raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte8)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  read_uint64(self.segment.data, offset)
}

///|
pub fn ListReader::get_float32(
  self : ListReader,
  index : Int,
) -> Float raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte4)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 4
  read_float32(self.segment.data, offset)
}

///|
pub fn ListReader::get_float64(
  self : ListReader,
  index : Int,
) -> Double raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte8)
  ensure_reader_list_index(self, index)
  let offset = self.data_start_byte + index * 8
  read_float64(self.segment.data, offset)
}

///|
pub fn ListReader::get_pointer(
  self : ListReader,
  index : Int,
) -> Pointer raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Pointer)
  ensure_reader_list_index(self, index)
  let word_index = self.data_start_word + index
  Reader::read_pointer_at(self.reader, self.segment, word_index)
}

///|
pub fn ListReader::get_struct(
  self : ListReader,
  index : Int,
) -> StructReader raise CapnpError {
  if self.element_kind != ListElementKind::Composite {
    raise CapnpError::InvalidList("Expected composite list")
  }
  ensure_reader_list_index(self, index)
  let element_words = self.struct_data_words + self.struct_ptr_words
  let element_word_index = self.data_start_word + index * element_words
  let data_start_byte = element_word_index * 8
  let data_size_bytes = self.struct_data_words * 8
  let data = self.segment.data[data_start_byte:data_start_byte + data_size_bytes]
  StructReader::{
    reader: self.reader,
    segment: self.segment,
    data,
    ptr_start_word: element_word_index + self.struct_data_words,
    ptr_count: self.struct_ptr_words,
  }
}

///|
pub fn ListReader::get_text(
  self : ListReader,
  index : Int,
) -> String raise CapnpError {
  let list = ListReader::get_pointer(self, index).as_list()
  ListReader::to_text(list)
}

///|
pub fn ListReader::get_data(
  self : ListReader,
  index : Int,
) -> Bytes raise CapnpError {
  let list = ListReader::get_pointer(self, index).as_list()
  ListReader::to_bytes(list)
}

///|
pub fn ListReader::to_bytes(self : ListReader) -> Bytes raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte1)
  let buffer : Array[Byte] = Array::new()
  for i = 0; i < self.length; i = i + 1 {
    buffer.push(self.segment.data[self.data_start_byte + i])
  }
  Bytes::from_array(buffer)
}

///|
pub fn ListReader::to_text(self : ListReader) -> String raise CapnpError {
  ensure_reader_list_kind(self, ListElementKind::Byte1)
  if self.length == 0 {
    return ""
  }
  let last = self.segment.data[self.data_start_byte + self.length - 1]
  if last != 0 {
    raise CapnpError::InvalidText("Text list missing NUL terminator")
  }
  let bytes = self.segment.data[self.data_start_byte:self.data_start_byte +
    self.length -
    1]
  @encoding/utf8.decode(bytes) catch {
    _ => raise CapnpError::InvalidText("Text list is not valid UTF-8")
  }
}

///|
fn check_struct_range(
  reader : StructReader,
  offset : Int,
  size : Int,
) -> Unit raise CapnpError {
  let limit = reader.data.length()
  if offset < 0 || offset + size > limit {
    raise CapnpError::PointerOutOfBounds(offset + size, limit)
  }
}

///|
fn ensure_reader_list_index(
  reader : ListReader,
  index : Int,
) -> Unit raise CapnpError {
  if index < 0 || index >= reader.length {
    raise CapnpError::InvalidList("List index out of range")
  }
}

///|
fn ensure_reader_list_kind(
  reader : ListReader,
  expected : ListElementKind,
) -> Unit raise CapnpError {
  if reader.element_kind != expected {
    raise CapnpError::InvalidList(
      "Expected list kind \{expected}, got \{reader.element_kind}",
    )
  }
}

///|
fn Reader::bump_traversal(self : Reader, words : Int) -> Unit raise CapnpError {
  let next = self.traversed + words
  if next > self.traversal_limit {
    raise CapnpError::TraversalLimitExceeded(self.traversal_limit)
  }
  self.traversed = next
}

///|
fn Reader::read_pointer_at(
  self : Reader,
  segment : Segment,
  word_index : Int,
) -> Pointer raise CapnpError {
  let byte_offset = word_index * 8
  if byte_offset + 8 > segment.data.length() {
    raise CapnpError::PointerOutOfBounds(byte_offset + 8, segment.data.length())
  }
  let word = read_pointer(segment.data, byte_offset)
  if word == 0 {
    return Pointer::Null
  }
  let parsed = parse_pointer(word)
  match parsed {
    PointerWord::Struct(ptr) =>
      Pointer::Struct(Reader::decode_struct(self, ptr, segment, word_index))
    PointerWord::List(ptr) =>
      Pointer::List(Reader::decode_list(self, ptr, segment, word_index, None))
    PointerWord::Far(ptr) => {
      let (target_seg, ptr_index, landing, tag_word) = Reader::resolve_far_pointer(
        self, ptr,
      )
      match landing {
        PointerWord::Struct(sptr) =>
          Pointer::Struct(
            Reader::decode_struct(self, sptr, target_seg, ptr_index),
          )
        PointerWord::List(lptr) =>
          Pointer::List(
            Reader::decode_list(self, lptr, target_seg, ptr_index, tag_word),
          )
        PointerWord::Capability(cptr) => Pointer::Capability(cptr.index)
        _ => raise CapnpError::InvalidPointer("Unsupported far pointer target")
      }
    }
    PointerWord::Capability(ptr) => Pointer::Capability(ptr.index)
    _ => raise CapnpError::InvalidPointerKind((word & 0x3).to_uint())
  }
}

///|
fn Reader::resolve_far_pointer(
  self : Reader,
  far_ptr : FarPointer,
) -> (Segment, Int, PointerWord, UInt64?) raise CapnpError {
  let target_id = far_ptr.segment_id.reinterpret_as_int()
  if target_id < 0 || target_id >= self.message.segments.length() {
    raise CapnpError::InvalidPointer(
      "Far pointer refers to non-existent segment",
    )
  }
  let target_seg = self.message.segments[target_id]
  let landing_index = far_ptr.offset_words.reinterpret_as_int()
  let landing_byte = landing_index * 8
  if landing_byte + 8 > target_seg.data.length() {
    raise CapnpError::PointerOutOfBounds(
      landing_byte + 8,
      target_seg.data.length(),
    )
  }
  if far_ptr.two_word {
    if landing_byte + 16 > target_seg.data.length() {
      raise CapnpError::PointerOutOfBounds(
        landing_byte + 16,
        target_seg.data.length(),
      )
    }
    let word0 = read_pointer(target_seg.data, landing_byte)
    let word1 = read_pointer(target_seg.data, landing_byte + 8)
    let parsed0 = parse_pointer(word0)
    match parsed0 {
      PointerWord::Far(next_far) => {
        let (seg, index, inner, _tag) = Reader::resolve_far_pointer(
          self, next_far,
        )
        (seg, index, inner, Some(word1))
      }
      _ => (target_seg, landing_index, parsed0, Some(word1))
    }
  } else {
    let word = read_pointer(target_seg.data, landing_byte)
    (target_seg, landing_index, parse_pointer(word), None)
  }
}

///|
fn Reader::decode_struct(
  self : Reader,
  ptr : StructPointer,
  segment : Segment,
  ptr_word_index : Int,
) -> StructReader raise CapnpError {
  let data_start_word = ptr_word_index + 1 + ptr.offset_words
  if data_start_word < 0 {
    raise CapnpError::InvalidPointer("Struct pointer offset underflow")
  }
  let data_start_byte = data_start_word * 8
  let data_size_bytes = ptr.data_words.to_int() * 8
  let ptr_size_bytes = ptr.ptr_words.to_int() * 8
  let total_end = data_start_byte + data_size_bytes + ptr_size_bytes
  if total_end > segment.data.length() {
    raise CapnpError::PointerOutOfBounds(total_end, segment.data.length())
  }
  let data = segment.data[data_start_byte:data_start_byte + data_size_bytes]
  let ptr_start_word = (data_start_byte + data_size_bytes) / 8
  Reader::bump_traversal(self, ptr.data_words.to_int() + ptr.ptr_words.to_int())
  StructReader::{
    reader: self,
    segment,
    data,
    ptr_start_word,
    ptr_count: ptr.ptr_words.to_int(),
  }
}

///|
fn Reader::decode_list(
  self : Reader,
  ptr : ListPointer,
  segment : Segment,
  ptr_word_index : Int,
  tag_word : UInt64?,
) -> ListReader raise CapnpError {
  let data_start_word = ptr_word_index + 1 + ptr.offset_words
  if data_start_word < 0 {
    raise CapnpError::InvalidPointer("List pointer offset underflow")
  }
  let data_start_byte = data_start_word * 8
  match ptr.element_kind {
    ListElementKind::Void => {
      Reader::bump_traversal(self, 0)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Void,
        length: ptr.size.reinterpret_as_int(),
        data_start_word,
        data_start_byte,
        element_size_bytes: 0,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Bit1 => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = (count + 7) / 8
      if data_start_byte + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + byte_count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (byte_count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Bit1,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 1,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte1 => {
      let count = ptr.size.reinterpret_as_int()
      if data_start_byte + count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Byte1,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 1,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte2 => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = count * 2
      if data_start_byte + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + byte_count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (byte_count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Byte2,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 2,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte4 => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = count * 4
      if data_start_byte + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + byte_count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (byte_count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Byte4,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 4,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Byte8 => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = count * 8
      if data_start_byte + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + byte_count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (byte_count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Byte8,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Pointer => {
      let count = ptr.size.reinterpret_as_int()
      let byte_count = count * 8
      if data_start_byte + byte_count > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + byte_count,
          segment.data.length(),
        )
      }
      Reader::bump_traversal(self, (byte_count + 7) / 8)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Pointer,
        length: count,
        data_start_word,
        data_start_byte,
        element_size_bytes: 8,
        struct_data_words: 0,
        struct_ptr_words: 0,
      }
    }
    ListElementKind::Composite => {
      let total_words = ptr.size.reinterpret_as_int()
      if data_start_byte + total_words * 8 > segment.data.length() {
        raise CapnpError::PointerOutOfBounds(
          data_start_byte + total_words * 8,
          segment.data.length(),
        )
      }
      let tag = match tag_word {
        Some(word) => word
        None => read_pointer(segment.data, data_start_byte)
      }
      let parsed = parse_pointer(tag)
      let (element_count, data_words, ptr_words) = match parsed {
        PointerWord::Struct(tag_struct) =>
          (
            tag_struct.offset_words,
            tag_struct.data_words.to_int(),
            tag_struct.ptr_words.to_int(),
          )
        _ => raise CapnpError::InvalidList("Invalid composite list tag")
      }
      if element_count < 0 {
        raise CapnpError::InvalidList("Negative composite list length")
      }
      let element_words = data_words + ptr_words
      let expected_total = match tag_word {
        Some(_) => element_count * element_words
        None => 1 + element_count * element_words
      }
      if expected_total != total_words {
        raise CapnpError::InvalidList("Composite list size mismatch")
      }
      let list_start_word = match tag_word {
        Some(_) => data_start_word
        None => data_start_word + 1
      }
      Reader::bump_traversal(self, total_words)
      ListReader::{
        reader: self,
        segment,
        element_kind: ListElementKind::Composite,
        length: element_count,
        data_start_word: list_start_word,
        data_start_byte: list_start_word * 8,
        element_size_bytes: element_words * 8,
        struct_data_words: data_words,
        struct_ptr_words: ptr_words,
      }
    }
  }
}
