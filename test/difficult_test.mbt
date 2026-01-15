///|
fn decode_difficult_root(bytes : Bytes) -> @capnp.StructDecoder raise {
  let decoder = @capnp.Decoder::from_bytes(bytes[:])
  decoder.root().as_struct()
}

///|
test "difficult_nested" {
  let bytes = difficult_nested_fixture
  let root = decode_difficult_root(bytes)
  inspect(root.read_text(0), content="deep")
  let matrix = root.read_list(1)
  let matrix_values : Array[String] = []
  for i = 0; i < matrix.length(); i = i + 1 {
    let row = matrix.get_pointer(i).as_list()
    let row_values : Array[Int] = []
    for j = 0; j < row.length(); j = j + 1 {
      row_values.push(row.get_int16(j).to_int())
    }
    matrix_values.push(row_values.to_string())
  }
  inspect(matrix_values, content="[\"[1, 2]\", \"[-3, 4, 5]\"]")
  let nodes = root.read_list(2)
  let node_values : Array[String] = []
  for i = 0; i < nodes.length(); i = i + 1 {
    let node = nodes.get_struct(i)
    node_values.push("\{node.read_uint16(0).to_int()}:\{node.read_text(0)}")
  }
  inspect(node_values, content="[\"7:x\", \"9:yy\"]")
  let payload = root.read_list(3)
  let payload_values : Array[Int] = []
  for i = 0; i < payload.length(); i = i + 1 {
    payload_values.push(payload.get_uint8(i).to_int())
  }
  inspect(payload_values, content="[0, 1, 2, 255]")
}

///|
test "difficult_union_and_groups" {
  let bytes = difficult_union_fixture
  let root = decode_difficult_root(bytes)
  let child = root.read_pointer(0).as_struct()
  inspect(child.read_int32(0), content="-9")
  let flags = root.read_list(1)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  inspect(flag_values, content="[true, false, true, true]")
  let groups = root.read_list(2)
  let group_values : Array[String] = []
  for i = 0; i < groups.length(); i = i + 1 {
    let group = groups.get_pointer(i).as_list()
    let item_values : Array[Int] = []
    for j = 0; j < group.length(); j = j + 1 {
      let item = group.get_struct(j)
      item_values.push(item.read_int32(0))
    }
    group_values.push(item_values.to_string())
  }
  inspect(group_values, content="[\"[1, -2]\", \"[3]\"]")
}
