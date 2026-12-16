///|
fn decode_medium_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "medium_structs_and_lists" {
  let bytes = medium_root_fixture
  let root = decode_medium_root(bytes)
  inspect(root.read_text(0), content="medium")
  let values = root.read_list(1)
  let int_values : Array[Int32] = []
  for i = 0; i < values.length(); i = i + 1 {
    int_values.push(values.get_int16(i).to_int())
  }
  debug_inspect(int_values, content="[10, -20, 30]")
  let child = root.read_pointer(2).as_struct()
  debug_inspect(
    (child.read_int32(0), child.read_text(0)),
    content="(7, \"child\")",
  )
  let children = root.read_list(3)
  let child_values : Array[String] = []
  for i = 0; i < children.length(); i = i + 1 {
    let item = children.get_struct(i)
    child_values.push("\{item.read_int32(0)}:\{item.read_text(0)}")
  }
  debug_inspect(child_values, content="[\"1:one\", \"2:two\"]")
}

///|
test "medium_list_root" {
  let bytes = medium_list_fixture
  let root = decode_medium_root(bytes)
  let items = root.read_list(0)
  let item_values : Array[String] = []
  for i = 0; i < items.length(); i = i + 1 {
    let item = items.get_struct(i)
    item_values.push("\{item.read_int32(0)}:\{item.read_text(0)}")
  }
  debug_inspect(item_values, content="[\"-1:a\", \"5:bb\"]")
  let flags = root.read_list(1)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  debug_inspect(flag_values, content="[true, false, true, false]")
}

///|
test "medium_numbers" {
  let bytes = medium_numbers_fixture
  let root = decode_medium_root(bytes)
  inspect(root.read_text(0), content="nums")
  let numbers = root.read_list(1)
  let number_values : Array[Int32] = []
  for i = 0; i < numbers.length(); i = i + 1 {
    number_values.push(numbers.get_int32(i))
  }
  debug_inspect(number_values, content="[-1, 2, 300]")
  let flags = root.read_list(2)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  debug_inspect(flag_values, content="[true, false, true]")
}

///|
test "medium_mixed" {
  let bytes = medium_mixed_fixture
  let root = decode_medium_root(bytes)
  debug_inspect(root.read_uint64(0), content="42")
  let tags = root.read_list(0)
  let tag_values : Array[String] = []
  for i = 0; i < tags.length(); i = i + 1 {
    tag_values.push(tags.get_text(i))
  }
  debug_inspect(tag_values, content="[\"x\", \"yy\"]")
  let payload = root.read_list(1)
  let payload_values : Array[Int32] = []
  for i = 0; i < payload.length(); i = i + 1 {
    payload_values.push(payload.get_uint8(i).to_int())
  }
  debug_inspect(payload_values, content="[9, 8]")
  let child = root.read_pointer(2).as_struct()
  debug_inspect(
    (child.read_int32(0), child.read_text(0)),
    content="(3, \"kid\")",
  )
}
