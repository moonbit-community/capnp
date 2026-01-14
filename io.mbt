///|
/// Trait representing the reader
pub(open) trait IOReader {
  /// Reads bytes into a fixed-size array from the given offset up to max_length.
  /// If EOF is reached, return None.
  read(Self, FixedArray[Byte], offset? : Int, max_length? : Int) -> Int? raise
}

///|
/// Trait representing the Writer
pub(open) trait IOWriter {
  write(Self, BytesView) -> Unit raise
}

///|
struct BytesReader {
  data : Bytes
  len : Int
  mut start : Int
} derive(Show)

///|
pub fn BytesReader::from_bytes(data : Bytes) -> BytesReader {
  { data, len: data.length(), start: 0 }
}

///|
pub impl IOReader for BytesReader with read(
  self,
  bytes : FixedArray[Byte],
  offset? : Int = 0,
  max_length? : Int = bytes.length() - offset,
) -> Int? {
  if offset >= self.len || max_length <= 0 || self.start >= self.len {
    return None
  }
  let offset = offset % bytes.length()
  let read_length = @cmp.minimum(
    @cmp.minimum(bytes.length() - offset, max_length),
    self.len - self.start,
  )
  bytes.blit_from_bytes(offset, self.data, self.start, read_length)
  self.start += read_length
  Some(read_length)
}

///|
pub(all) struct LimitedReader[T] {
  reader : T
  mut limit : Int?
}

///|
pub fn[T] LimitedReader::new(reader : T, limit? : Int) -> LimitedReader[T] {
  { reader, limit }
}

///|
pub impl[T : IOReader] IOReader for LimitedReader[T] with read(
  self,
  bytes : FixedArray[Byte],
  offset? : Int = 0,
  max_length? : Int = bytes.length() - offset,
) -> Int? {
  if self.limit is Some(0) {
    return None
  }
  let max_length = if self.limit is Some(limit) {
    @cmp.minimum(limit, max_length)
  } else {
    max_length
  }
  let read_length = self.reader.read(bytes, offset~, max_length~)
  if read_length is Some(length) && self.limit is Some(limit) {
    self.limit = Some(limit - length)
  }
  read_length
}

///|
pub impl IOWriter for @buffer.Buffer with write(self, bytes : BytesView) raise {
  self.write_bytesview(bytes)
}
