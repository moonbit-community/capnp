///|
test "encode_primitives_fixture" {
  let builder = @capnp.MessageBuilder::new()
  let root = @capnp.MessageBuilder::init_root_struct(builder, 6, 0)
  root.set_bool(0, true)
  root.set_int8(1, -42)
  root.set_int16(2, (-1000 : Int16))
  root.set_int32(4, -100000)
  root.set_int64(8, (-10000000000 : Int64))
  root.set_uint8(16, (255 : Byte))
  root.set_uint16(18, (65535 : UInt16))
  root.set_uint32(20, (0xffffffff : UInt))
  root.set_uint64(24, (0xffffffffffffffff : UInt64))
  root.set_float32(32, 3.14159)
  root.set_float64(40, 3.141592653589793)
  let bytes = builder.to_bytes()
  let fixture = primitives_fixture()
  assert_bytes_eq(bytes, fixture)
}

///|
test "encode_complex_fixture" {
  let builder = @capnp.MessageBuilder::new()
  let root = @capnp.MessageBuilder::init_root_struct(builder, 2, 2)
  root.set_uint64(0, (123456789 : UInt64))
  root.set_float64(8, 3.14159)
  root.set_text(0, "test string")
  root.set_null(1)
  let bytes = builder.to_bytes()
  let fixture = complex_fixture()
  assert_bytes_eq(bytes, fixture)
}
