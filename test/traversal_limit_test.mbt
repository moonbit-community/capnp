///|
test "traversal_limit_struct" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint64(0, (1 : UInt64))
  let bytes = writer.to_bytes()
  let decoder = @capnp.Decoder::from_bytes(bytes, traversal_limit=0)
  try decoder.root() catch {
    TraversalLimitExceeded(0) => ()
    err => raise err
  } noraise {
    _ => fail("expected traversal limit error")
  }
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
  let decoder = @capnp.Decoder::from_bytes(bytes, traversal_limit=1)
  try decoder.root() catch {
    TraversalLimitExceeded(1) => ()
    err => raise err
  } noraise {
    _ => fail("expected traversal limit error")
  }
}
