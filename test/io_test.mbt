///|
struct ChunkedReader {
  data : Bytes
  mut offset : Int32
  chunk : Int32
}

///|
impl @capnp.IOReader for ChunkedReader with fn read(
  self,
  bytes : FixedArray[Byte],
  offset~ : Int32 = 0,
  max_length~ : Int32 = bytes.length() - offset,
) -> Int32? {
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
test "reader and element kind debug representations" {
  let reader = @capnp.BytesReader::from_bytes(b"ab")
  debug_inspect(
    reader,
    content=(
      #|{ data: <Bytes: [0x61, 0x62]>, len: 2, start: 0 }
    ),
  )
  debug_inspect(@capnp.ListElementKind::Byte1, content="Byte1")
  debug_inspect(@capnp.ListElementKind::Composite, content="Composite")
}

///|
test "io_read_single_segment" {
  let bytes = single_segment_message
  let reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 2, }
  let msg = @capnp.Message::read_from(reader)
  assert_bytes_eq(msg.encode(), bytes)
}

///|
test "io_read_two_segments" {
  let bytes = two_segment_message
  let reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 3, }
  let msg = @capnp.Message::read_from(reader)
  assert_bytes_eq(msg.encode(), bytes)
}

///|
test "io_write_message" {
  let msg = @capnp.Message::parse(two_segment_message[:])
  let buffer = @buffer.Buffer()
  msg.write_to(buffer)
  assert_bytes_eq(buffer.to_bytes(), two_segment_message)
}

///|
test "decoder_from_io" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint32(0, (123 : UInt32))
  let bytes = writer.to_bytes()
  let io_reader = ChunkedReader::{ data: bytes, offset: 0, chunk: 1, }
  let decoder = @capnp.Decoder::from_reader(io_reader)
  inspect(decoder.root().as_struct().read_uint32(0), content="123")
}

///|
test "writer_write_to" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint32(0, (42 : UInt32))
  let buffer = @buffer.Buffer()
  writer.write_to(buffer)
  let decoder = @capnp.Decoder::from_bytes(buffer.to_bytes()[:])
  inspect(decoder.root().as_struct().read_uint32(0), content="42")
}
