///|
fn decode_simple_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "simple_bool" {
  let bytes = simple_bool_fixture()
  let root = decode_simple_root(bytes)
  inspect(root.read_bool(0), content="true")
}

///|
test "simple_int32" {
  let bytes = simple_int32_fixture()
  let root = decode_simple_root(bytes)
  inspect(root.read_int32(0), content="-123456")
}

///|
test "simple_uint64" {
  let bytes = simple_uint64_fixture()
  let root = decode_simple_root(bytes)
  inspect(root.read_uint64(0), content="9000000000000000000")
}

///|
test "simple_float64" {
  let bytes = simple_float64_fixture()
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
