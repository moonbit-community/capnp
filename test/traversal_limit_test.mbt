///|
test "traversal_limit_struct" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint64(0, (1 : UInt64))
  let bytes = writer.to_bytes()
  let result : Result[@capnp.Pointer, Error] = try? @capnp.Decoder::from_bytes(
    bytes[:],
    traversal_limit=0,
  ).root()
  guard result is Err(_) else { fail("expected traversal limit error") }
}

///|
test "traversal_limit_list" {
  let writer = @capnp.MessageWriter::new()
  let list = @capnp.MessageWriter::init_root_list(
    writer,
    @capnp.ListElementKind::Byte8,
    2,
  )
  list.set_uint64(0, (1 : UInt64))
  list.set_uint64(1, (2 : UInt64))
  let bytes = writer.to_bytes()
  let result : Result[@capnp.Pointer, Error] = try? @capnp.Decoder::from_bytes(
    bytes[:],
    traversal_limit=1,
  ).root()
  guard result is Err(_) else { fail("expected traversal limit error") }
}
