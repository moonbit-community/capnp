///|
fn decode_simple_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "simple_bool" {
  let bytes = simple_bool_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_bool(0), content="true")
}

///|
test "simple_int32" {
  let bytes = simple_int32_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_int32(0), content="-123456")
}

///|
test "simple_int8" {
  let bytes = simple_int8_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_int8(0), content="-42")
}

///|
test "simple_uint64" {
  let bytes = simple_uint64_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_uint64(0), content="9000000000000000000")
}

///|
test "simple_uint16" {
  let bytes = simple_uint16_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_uint16(0).to_int(), content="65535")
}

///|
test "simple_float64" {
  let bytes = simple_float64_fixture
  let root = decode_simple_root(bytes)
  assert_true(
    Double::is_close(
      root.read_float64(0),
      -2.25,
      relative_tolerance=0.000000000001,
      absolute_tolerance=0.000000000001,
    ),
  )
}

///|
test "simple_float32" {
  let bytes = simple_float32_fixture
  let root = decode_simple_root(bytes)
  assert_true(
    Float::is_close(
      root.read_float32(0),
      3.5,
      relative_tolerance=0.0000001,
      absolute_tolerance=0.0000001,
    ),
  )
}

///|
test "simple_text" {
  let bytes = simple_text_fixture
  let root = decode_simple_root(bytes)
  inspect(root.read_text(0), content="hello")
}

///|
test "simple_bytes" {
  let bytes = simple_bytes_fixture
  let root = decode_simple_root(bytes)
  let list = root.read_list(0)
  let values : Array[Int32] = []
  for i = 0; i < list.length(); i = i + 1 {
    values.push(list.get_uint8(i).to_int())
  }
  debug_inspect(values, content="[0, 1, 2, 255]")
}

///|
test "simple_bool_list" {
  let bytes = simple_bool_list_fixture
  let root = decode_simple_root(bytes)
  let list = root.read_list(0)
  let values : Array[Bool] = []
  for i = 0; i < list.length(); i = i + 1 {
    values.push(list.get_bool(i))
  }
  debug_inspect(values, content="[true, false, true, true]")
}

///|
test "simple_text_list" {
  let bytes = simple_text_list_fixture
  let root = decode_simple_root(bytes)
  let list = root.read_list(0)
  let values : Array[String] = []
  for i = 0; i < list.length(); i = i + 1 {
    values.push(list.get_text(i))
  }
  debug_inspect(values, content="[\"a\", \"bb\", \"\"]")
}
