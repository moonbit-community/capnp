///|
test "roundtrip_text_and_data" {
  let builder = @capnp.MessageBuilder::new()
  let root = @capnp.MessageBuilder::init_root_struct(builder, 0, 2)
  root.set_text(0, "hello")
  let data = Bytes::from_array([0x01, 0x02, 0xff])
  root.set_data(1, data[:])
  let bytes = builder.to_bytes()
  let reader = @capnp.Reader::from_bytes(bytes[:])
  let struct_reader = reader.root().as_struct()
  inspect(struct_reader.read_text(0), content="hello")
  let decoded = struct_reader.read_data(1)
  let decoded_ints = decoded.to_array().map(b => b.to_int())
  inspect(decoded_ints, content="[1, 2, 255]")
}

///|
test "roundtrip_text_list" {
  let builder = @capnp.MessageBuilder::new()
  let list = @capnp.MessageBuilder::init_root_list(
    builder,
    @capnp.ListElementKind::Pointer,
    3,
  )
  list.set_text(0, "a")
  list.set_text(1, "")
  list.set_text(2, "capnp")
  let bytes = builder.to_bytes()
  let reader = @capnp.Reader::from_bytes(bytes[:])
  let list_reader = reader.root().as_list()
  let values : Array[String] = []
  for i = 0; i < list_reader.length(); i = i + 1 {
    values.push(list_reader.get_text(i))
  }
  inspect(values, content="[\"a\", \"\", \"capnp\"]")
}

///|
test "roundtrip_bool_list" {
  let builder = @capnp.MessageBuilder::new()
  let list = @capnp.MessageBuilder::init_root_list(
    builder,
    @capnp.ListElementKind::Bit1,
    10,
  )
  let expected : Array[Bool] = [
    true, false, true, true, false, false, true, false, true, false,
  ]
  for i = 0; i < expected.length(); i = i + 1 {
    list.set_bool(i, expected[i])
  }
  let bytes = builder.to_bytes()
  let reader = @capnp.Reader::from_bytes(bytes[:])
  let list_reader = reader.root().as_list()
  let values : Array[Bool] = []
  for i = 0; i < list_reader.length(); i = i + 1 {
    values.push(list_reader.get_bool(i))
  }
  inspect(
    values,
    content="[true, false, true, true, false, false, true, false, true, false]",
  )
}

///|
test "roundtrip_composite_list" {
  let builder = @capnp.MessageBuilder::new()
  let root = @capnp.MessageBuilder::init_root_struct(builder, 0, 1)
  let list = root.init_composite_list(0, 2, 1, 1)
  let first = list.struct_at(0)
  first.set_uint32(0, (123 : UInt))
  first.set_text(0, "first")
  let second = list.struct_at(1)
  second.set_uint32(0, (456 : UInt))
  second.set_text(0, "second")
  let bytes = builder.to_bytes()
  let reader = @capnp.Reader::from_bytes(bytes[:])
  let list_reader = reader.root().as_struct().read_list(0)
  let first_reader = list_reader.get_struct(0)
  inspect(
    (first_reader.read_uint32(0), first_reader.read_text(0)),
    content="(123, \"first\")",
  )
  let second_reader = list_reader.get_struct(1)
  inspect(
    (second_reader.read_uint32(0), second_reader.read_text(0)),
    content="(456, \"second\")",
  )
}
