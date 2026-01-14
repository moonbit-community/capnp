///|
struct ChunkedReader {
  data : Bytes
  mut offset : Int
  chunk : Int
}

///|
impl @capnp.IOReader for ChunkedReader with read(
  self,
  bytes : FixedArray[Byte],
  offset? : Int = 0,
  max_length? : Int = bytes.length() - offset,
) -> Int? {
  if self.offset >= self.data.length() || max_length <= 0 {
    return None
  }
  let offset = offset % bytes.length()
  let read_length = @cmp.minimum(
    @cmp.minimum(bytes.length() - offset, max_length),
    @cmp.minimum(self.data.length() - self.offset, self.chunk),
  )
  bytes.blit_from_bytes(offset, self.data, self.offset, read_length)
  self.offset += read_length
  Some(read_length)
}

///|
test "io_read_single_segment" {
  let bytes = single_segment_message()
  let reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 2 }
  let msg = @capnp.Message::read_from(reader)
  assert_eq(msg.segments.length(), 1)
  assert_bytes_eq(msg.segments[0].data.to_bytes(), incrementing_data_8())
}

///|
test "io_read_two_segments" {
  let bytes = two_segment_message()
  let reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 3 }
  let msg = @capnp.Message::read_from(reader)
  assert_eq(msg.segments.length(), 2)
  assert_bytes_eq(msg.segments[0].data.to_bytes(), incrementing_data_8())
  assert_bytes_eq(msg.segments[1].data.to_bytes(), incrementing_data_8())
}

///|
test "io_write_message" {
  let msg = @capnp.parse_message(two_segment_message()[:])
  let buffer = @buffer.new()
  msg.write_to(buffer)
  assert_bytes_eq(buffer.to_bytes(), two_segment_message())
}

///|
test "decoder_from_io" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint32(0, (123 : UInt))
  let bytes = writer.to_bytes()
  let io_reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 1 }
  let decoder = @capnp.Decoder::from_reader(io_reader)
  inspect(decoder.root().as_struct().read_uint32(0), content="123")
}

///|
test "writer_write_to" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint32(0, (42 : UInt))
  let buffer = @buffer.new()
  writer.write_to(buffer)
  let decoder = @capnp.Decoder::from_bytes(buffer.to_bytes()[:])
  inspect(decoder.root().as_struct().read_uint32(0), content="42")
}
