///|
fn assert_convert_root(root : @capnp.StructDecoder) -> Unit raise {
  let texts = root.read_list(0)
  let text_values : Array[String] = []
  for i = 0; i < texts.length(); i = i + 1 {
    text_values.push(texts.get_text(i))
  }
  debug_inspect(text_values, content="[\"alpha\", \"beta\"]")
  let ints = root.read_list(1)
  let int_values : Array[Int32] = []
  for i = 0; i < ints.length(); i = i + 1 {
    int_values.push(ints.get_int32(i))
  }
  debug_inspect(int_values, content="[1, -2, 3]")
  let flags = root.read_list(2)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  debug_inspect(flag_values, content="[true, false, true]")
  let u16s = root.read_list(3)
  let u16_values : Array[Int32] = []
  for i = 0; i < u16s.length(); i = i + 1 {
    u16_values.push(u16s.get_uint16(i).to_int())
  }
  debug_inspect(u16_values, content="[1, 65535]")
  let child = root.read_pointer(4).as_struct()
  debug_inspect(
    (child.read_uint32(0), child.read_text(0)),
    content="(123, \"kid\")",
  )
  let children = root.read_list(5)
  let child_values : Array[String] = []
  for i = 0; i < children.length(); i = i + 1 {
    let item = children.get_struct(i)
    child_values.push("\{item.read_uint32(0)}:\{item.read_text(0)}")
  }
  debug_inspect(child_values, content="[\"1:one\", \"2:two\"]")
}

///|
test "capnp_convert_single_segment" {
  let bytes = convert_root_single_segment
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let root = decoder.root().as_struct()
  assert_convert_root(root)
}

///|
test "capnp_convert_multi_segment" {
  let bytes = convert_root_multi_segment
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let root = decoder.root().as_struct()
  assert_convert_root(root)
}
