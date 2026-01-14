///|
test "roundtrip_text_and_data" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 0, 2)
  root.set_text(0, "hello")
  let data = Bytes::from_array([0x01, 0x02, 0xff])
  root.set_data(1, data[:])
  let bytes = writer.to_bytes()
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let struct_decoder = decoder.root().as_struct()
  inspect(struct_decoder.read_text(0), content="hello")
  let decoded = struct_decoder.read_data(1)
  let decoded_ints = decoded.to_array().map(b => b.to_int())
  inspect(decoded_ints, content="[1, 2, 255]")
}

///|
test "roundtrip_text_list" {
  let writer = @capnp.MessageWriter::new()
  let list = @capnp.MessageWriter::init_root_list(
    writer,
    @capnp.ListElementKind::Pointer,
    3,
  )
  list.set_text(0, "a")
  list.set_text(1, "")
  list.set_text(2, "capnp")
  let bytes = writer.to_bytes()
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let list_decoder = decoder.root().as_list()
  let values : Array[String] = []
  for i = 0; i < list_decoder.length(); i = i + 1 {
    values.push(list_decoder.get_text(i))
  }
  inspect(values, content="[\"a\", \"\", \"capnp\"]")
}

///|
test "roundtrip_bool_list" {
  let writer = @capnp.MessageWriter::new()
  let list = @capnp.MessageWriter::init_root_list(
    writer,
    @capnp.ListElementKind::Bit1,
    10,
  )
  let expected : Array[Bool] = [
    true, false, true, true, false, false, true, false, true, false,
  ]
  for i = 0; i < expected.length(); i = i + 1 {
    list.set_bool(i, expected[i])
  }
  let bytes = writer.to_bytes()
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let list_decoder = decoder.root().as_list()
  let values : Array[Bool] = []
  for i = 0; i < list_decoder.length(); i = i + 1 {
    values.push(list_decoder.get_bool(i))
  }
  inspect(
    values,
    content="[true, false, true, true, false, false, true, false, true, false]",
  )
}

///|
test "roundtrip_composite_list" {
  let writer = @capnp.MessageWriter::new()
  let root = @capnp.MessageWriter::init_root_struct(writer, 0, 1)
  let list = root.init_composite_list(0, 2, 1, 1)
  let first = list.struct_at(0)
  first.set_uint32(0, (123 : UInt))
  first.set_text(0, "first")
  let second = list.struct_at(1)
  second.set_uint32(0, (456 : UInt))
  second.set_text(0, "second")
  let bytes = writer.to_bytes()
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let list_decoder = decoder.root().as_struct().read_list(0)
  let first_decoder = list_decoder.get_struct(0)
  inspect(
    (first_decoder.read_uint32(0), first_decoder.read_text(0)),
    content="(123, \"first\")",
  )
  let second_decoder = list_decoder.get_struct(1)
  inspect(
    (second_decoder.read_uint32(0), second_decoder.read_text(0)),
    content="(456, \"second\")",
  )
}
