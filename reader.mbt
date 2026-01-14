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
pub fn Reader::from_bytes(data : Bytes) -> Reader {
  Reader::{ data: data[0:data.length()], position: 0, length: data.length() }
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
        low.reinterpret_as_int() | (high.reinterpret_as_int() << 8),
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
    [u32le(v)] =>
      (
        v,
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
    [i32le(v)] =>
      (
        v,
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
    [u64le(v)] =>
      (
        v,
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
    [i64le(v)] =>
      (
        v,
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
