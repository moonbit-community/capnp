///|
fn decode_difficult_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "difficult_backwards_layout" {
  let bytes = difficult_backwards_fixture()
  let root = decode_difficult_root(bytes)
  inspect(root.read_text(0), content="difficult")
  let numbers = root.read_list(1)
  let number_values : Array[Int] = []
  for i = 0; i < numbers.length(); i = i + 1 {
    number_values.push(numbers.get_uint32(i).reinterpret_as_int())
  }
  inspect(number_values, content="[1, 2, 300]")
  let child = root.read_pointer(2).as_struct()
  inspect(child.read_int32(0), content="-9")
  let flags = root.read_list(3)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  inspect(flag_values, content="[true, false, true]")
}
