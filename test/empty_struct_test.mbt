///|
test "empty root matches capnp convert text:binary for struct Empty {}" {
  let writer = @capnp.MessageWriter::new()
  ignore(writer.init_root_struct(0, 0))
  let bytes = writer.to_bytes()
  assert_bytes_eq(
    bytes, b"\x00\x00\x00\x00\x01\x00\x00\x00\xfc\xff\xff\xff\x00\x00\x00\x00",
  )
  let root = @capnp.Decoder::from_bytes(bytes).root().as_struct()
  assert_eq(root.data_size_bytes(), 0)
  assert_eq(root.ptr_count(), 0)
}

///|
test "empty struct fields and pointer list entries differ from null" {
  let writer = @capnp.MessageWriter::new()
  let root = writer.init_root_struct(0, 2)
  root.set_null(0)
  ignore(root.init_struct(1, 0, 0))
  let decoded = @capnp.Decoder::from_bytes(writer.to_bytes()).root().as_struct()
  assert_true(decoded.read_pointer(0) is Null)
  ignore(decoded.read_pointer(1).as_struct())
  let writer = @capnp.MessageWriter::new()
  let list = writer.init_root_list(Pointer, 2)
  list.set_null(0)
  ignore(list.init_struct(1, 0, 0))
  let decoded = @capnp.Decoder::from_bytes(writer.to_bytes()).root().as_list()
  assert_true(decoded.get_pointer(0) is Null)
  ignore(decoded.get_pointer(1).as_struct())
}

///|
test "composite tags store element counts even for zero-sized elements" {
  for count in [0, 3] {
    let writer = @capnp.MessageWriter::new()
    let root = writer.init_root_struct(0, 1)
    ignore(root.init_composite_list(0, count, 0, 0))
    let decoded = @capnp.Decoder::from_bytes(writer.to_bytes())
      .root()
      .as_struct()
    assert_eq(decoded.read_list(0).length(), count)
  }
}
