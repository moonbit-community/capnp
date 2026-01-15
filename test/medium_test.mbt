///|
fn decode_medium_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "medium_structs_and_lists" {
  let bytes = medium_root_fixture()
  let root = decode_medium_root(bytes)
  inspect(root.read_text(0), content="medium")
  let values = root.read_list(1)
  let int_values : Array[Int] = []
  for i = 0; i < values.length(); i = i + 1 {
    int_values.push(values.get_int16(i).to_int())
  }
  inspect(int_values, content="[10, -20, 30]")
  let child = root.read_pointer(2).as_struct()
  inspect((child.read_int32(0), child.read_text(0)), content="(7, \"child\")")
  let children = root.read_list(3)
  let child_values : Array[String] = []
  for i = 0; i < children.length(); i = i + 1 {
    let item = children.get_struct(i)
    child_values.push("\{item.read_int32(0)}:\{item.read_text(0)}")
  }
  inspect(child_values, content="[\"1:one\", \"2:two\"]")
}

///|
test "medium_list_root" {
  let bytes = medium_list_fixture()
  let root = decode_medium_root(bytes)
  let items = root.read_list(0)
  let item_values : Array[String] = []
  for i = 0; i < items.length(); i = i + 1 {
    let item = items.get_struct(i)
    item_values.push("\{item.read_int32(0)}:\{item.read_text(0)}")
  }
  inspect(item_values, content="[\"-1:a\", \"5:bb\"]")
  let flags = root.read_list(1)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  inspect(flag_values, content="[true, false, true, false]")
}
