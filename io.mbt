///|
/// Trait representing the reader
pub(open) trait IOReader {
  /// Reads bytes into a fixed-size array from the given offset up to max_length.
  /// If EOF is reached, return None.
  fn read(Self, FixedArray[Byte], offset? : Int32, max_length? : Int32) -> Int32? raise
}

///|
/// Trait representing the Writer
pub(open) trait IOWriter {
  fn write(Self, BytesView) -> Unit raise
}

///|
#derive(Debug)
struct BytesReader {
  data : Bytes
  len : Int32
  mut start : Int32
}

///|
pub fn BytesReader::from_bytes(data : Bytes) -> BytesReader {
  { data, len: data.length(), start: 0, }
}

///|
pub impl IOReader for BytesReader with fn read(
  self,
  bytes : FixedArray[Byte],
  offset~ : Int32 = 0,
  max_length~ : Int32 = bytes.length() - offset,
) -> Int32? {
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
pub impl IOWriter for @buffer.Buffer with fn write(self, bytes : BytesView) {
  self.write_bytesview(bytes)
}
