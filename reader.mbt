///|
pub struct Reader {
  data : BytesView
  position : Int
  length : Int
}

///|
pub fn Reader::new(data : BytesView) -> Reader {
  Reader::{ data, position: 0, length: data.length() }
}

///|
pub fn Reader::position(self : Reader) -> Int {
  self.position
}

///|
pub fn Reader::remaining(self : Reader) -> Int {
  self.length - self.position
}

///|
pub fn Reader::with_position(self : Reader, pos : Int) -> Reader {
  Reader::{ data: self.data, position: pos, length: self.length }
}

///|
pub fn Reader::skip(self : Reader, n : Int) -> Reader {
  Reader::{ data: self.data, position: self.position + n, length: self.length }
}

///|
pub fn Reader::slice_and_advance(
  self : Reader,
  size : Int,
) -> (BytesView, Reader) {
  let view = self.data[self.position:self.position + size]
  (
    view,
    Reader::{
      data: self.data,
      position: self.position + size,
      length: self.length,
    },
  )
}

///|
pub fn Reader::read_u8(self : Reader) -> (UInt, Reader) raise CapnpError {
  if self.position + 1 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 1, self.length)
  }
  let view = self.data[self.position:self.position + 1]
  match view {
    [u8be(b)] =>
      (
        b,
        Reader::{
          data: self.data,
          position: self.position + 1,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read u8")
  }
}

///|
pub fn Reader::read_u16_le(self : Reader) -> (UInt, Reader) raise CapnpError {
  if self.position + 2 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 2, self.length)
  }
  let view = self.data[self.position:self.position + 2]
  match view {
    [u8le(low), u8le(high)] =>
      (
        low.to_uint64().to_uint() | (high.to_uint64().to_uint() << 8),
        Reader::{
          data: self.data,
          position: self.position + 2,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read u16 le")
  }
}

///|
pub fn Reader::read_i16_le(self : Reader) -> (Int, Reader) raise CapnpError {
  if self.position + 2 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 2, self.length)
  }
  let view = self.data[self.position:self.position + 2]
  match view {
    [u8le(low), u8le(high)] =>
      (
        low.to_int() | (high.to_int() << 8),
        Reader::{
          data: self.data,
          position: self.position + 2,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read i16 le")
  }
}

///|
pub fn Reader::read_u32_le(self : Reader) -> (UInt, Reader) raise CapnpError {
  if self.position + 4 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 4, self.length)
  }
  let view = self.data[self.position:self.position + 4]
  match view {
    [u8le(b0), u8le(b1), u8le(b2), u8le(b3)] =>
      (
        b0.to_uint64().to_uint() |
        (b1.to_uint64().to_uint() << 8) |
        (b2.to_uint64().to_uint() << 16) |
        (b3.to_uint64().to_uint() << 24),
        Reader::{
          data: self.data,
          position: self.position + 4,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read u32 le")
  }
}

///|
pub fn Reader::read_i32_le(self : Reader) -> (Int, Reader) raise CapnpError {
  if self.position + 4 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 4, self.length)
  }
  let view = self.data[self.position:self.position + 4]
  match view {
    [u8le(b0), u8le(b1), u8le(b2), u8le(b3)] =>
      (
        b0.to_int() |
        (b1.to_int() << 8) |
        (b2.to_int() << 16) |
        (b3.to_int() << 24),
        Reader::{
          data: self.data,
          position: self.position + 4,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read i32 le")
  }
}

///|
pub fn Reader::read_u64_le(self : Reader) -> (UInt64, Reader) raise CapnpError {
  if self.position + 8 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 8, self.length)
  }
  let view = self.data[self.position:self.position + 8]
  match view {
    [
      u8le(b0),
      u8le(b1),
      u8le(b2),
      u8le(b3),
      u8le(b4),
      u8le(b5),
      u8le(b6),
      u8le(b7),
    ] =>
      (
        b0.to_uint64() |
        (b1.to_uint64() << 8) |
        (b2.to_uint64() << 16) |
        (b3.to_uint64() << 24) |
        (b4.to_uint64() << 32) |
        (b5.to_uint64() << 40) |
        (b6.to_uint64() << 48) |
        (b7.to_uint64() << 56),
        Reader::{
          data: self.data,
          position: self.position + 8,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read u64 le")
  }
}

///|
pub fn Reader::read_i64_le(self : Reader) -> (Int64, Reader) raise CapnpError {
  if self.position + 8 > self.length {
    raise CapnpError::PointerOutOfBounds(self.position + 8, self.length)
  }
  let view = self.data[self.position:self.position + 8]
  match view {
    [
      u8le(b0),
      u8le(b1),
      u8le(b2),
      u8le(b3),
      u8le(b4),
      u8le(b5),
      u8le(b6),
      u8le(b7),
    ] =>
      (
        b0.to_int64() |
        (b1.to_int64() << 8) |
        (b2.to_int64() << 16) |
        (b3.to_int64() << 24) |
        (b4.to_int64() << 32) |
        (b5.to_int64() << 40) |
        (b6.to_int64() << 48) |
        (b7.to_int64() << 56),
        Reader::{
          data: self.data,
          position: self.position + 8,
          length: self.length,
        },
      )
    _ => raise CapnpError::Message("Failed to read i64 le")
  }
}

///|
pub fn Reader::read_pointer(self : Reader) -> (UInt, Reader) raise CapnpError {
  let (v, reader) = Reader::read_u64_le(self)
  (v.to_uint(), reader)
}

///|
pub fn Reader::read_bool_bit(
  self : Reader,
  bit_offset : Int,
) -> Bool raise CapnpError {
  let byte_offset = bit_offset / 8
  let bit_index = bit_offset % 8
  if self.position + byte_offset >= self.length {
    raise CapnpError::PointerOutOfBounds(
      self.position + byte_offset + 1,
      self.length,
    )
  }
  let view = self.data[self.position + byte_offset:self.position +
    byte_offset +
    1]
  match view {
    [u1be(bit), ..] => bit != 0
    _ => raise CapnpError::Message("Failed to read bool bit")
  }
}
