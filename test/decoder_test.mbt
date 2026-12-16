///|
test "decode_primitives_fixture" {
  let bytes = primitives_fixture
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let root = decoder.root().as_struct()
  let snapshot = (
    root.read_bool(0),
    root.read_int8(1),
    root.read_int16(2),
    root.read_int32(4),
    root.read_int64(8),
    root.read_uint8(16).to_int(),
    root.read_uint16(18),
    root.read_uint32(20),
    root.read_uint64(24),
  )
  debug_inspect(
    snapshot,
    content=(
      #|(
      #|  true,
      #|  -42,
      #|  -1000,
      #|  -100000,
      #|  -10000000000,
      #|  255,
      #|  65535,
      #|  4294967295,
      #|  18446744073709551615,
      #|)
    ),
  )
  let f32 = root.read_float32(32)
  let f64 = root.read_float64(40)
  assert_true(
    Float::is_close(
      f32,
      3.14159,
      relative_tolerance=0.000001,
      absolute_tolerance=0.000001,
    ),
  )
  assert_true(
    Double::is_close(
      f64,
      3.141592653589793,
      relative_tolerance=0.000000000001,
      absolute_tolerance=0.000000000001,
    ),
  )
}

///|
test "decode_list_fixture" {
  let bytes = list_fixture
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let root = decoder.root().as_struct()
  let bytes_list = root.read_list(0)
  let byte_values : Array[Int32] = []
  for i = 0; i < bytes_list.length(); i = i + 1 {
    byte_values.push(bytes_list.get_uint8(i).to_int())
  }
  debug_inspect(byte_values, content="[1, 2, 3, 4, 5]")
  let numbers_list = root.read_list(1)
  let numbers : Array[Int32] = []
  for i = 0; i < numbers_list.length(); i = i + 1 {
    numbers.push(numbers_list.get_int32(i))
  }
  debug_inspect(numbers, content="[10, 20, 30]")
  let strings_list = root.read_list(2)
  let strings : Array[String] = []
  for i = 0; i < strings_list.length(); i = i + 1 {
    strings.push(strings_list.get_text(i))
  }
  debug_inspect(strings, content="[\"hello\", \"world\"]")
  let floats_list = root.read_list(3)
  assert_true(
    Double::is_close(
      floats_list.get_float64(0),
      1.1,
      relative_tolerance=0.0000001,
      absolute_tolerance=0.0000001,
    ),
  )
  assert_true(
    Double::is_close(
      floats_list.get_float64(1),
      2.2,
      relative_tolerance=0.0000001,
      absolute_tolerance=0.0000001,
    ),
  )
  assert_true(
    Double::is_close(
      floats_list.get_float64(2),
      3.3,
      relative_tolerance=0.0000001,
      absolute_tolerance=0.0000001,
    ),
  )
}

///|
test "decode_complex_fixture" {
  let bytes = complex_fixture
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  let root = decoder.root().as_struct()
  let id = root.read_uint64(0)
  let value = root.read_float64(8)
  let name = root.read_text(0)
  let data = root.read_data(1)
  debug_inspect(
    (id, name, data.length()),
    content="(123456789, \"test string\", 0)",
  )
  assert_true(
    Double::is_close(
      value,
      3.14159,
      relative_tolerance=0.0000001,
      absolute_tolerance=0.0000001,
    ),
  )
}
