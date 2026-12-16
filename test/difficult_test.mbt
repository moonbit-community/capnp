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
    let row_values : Array[Int32] = []
    for j = 0; j < row.length(); j = j + 1 {
      row_values.push(row.get_int16(j).to_int())
    }
    matrix_values.push("\{Repr(row_values)}")
  }
  debug_inspect(matrix_values, content="[\"[1, 2]\", \"[-3, 4, 5]\"]")
  let nodes = root.read_list(2)
  let node_values : Array[String] = []
  for i = 0; i < nodes.length(); i = i + 1 {
    let node = nodes.get_struct(i)
    node_values.push("\{node.read_uint16(0).to_int()}:\{node.read_text(0)}")
  }
  debug_inspect(node_values, content="[\"7:x\", \"9:yy\"]")
  let payload = root.read_list(3)
  let payload_values : Array[Int32] = []
  for i = 0; i < payload.length(); i = i + 1 {
    payload_values.push(payload.get_uint8(i).to_int())
  }
  debug_inspect(payload_values, content="[0, 1, 2, 255]")
}

///|
test "difficult_union_and_groups" {
  let bytes = difficult_union_fixture
  let root = decode_difficult_root(bytes)
  let child = root.read_pointer(0).as_struct()
  debug_inspect(child.read_int32(0), content="-9")
  let flags = root.read_list(1)
  let flag_values : Array[Bool] = []
  for i = 0; i < flags.length(); i = i + 1 {
    flag_values.push(flags.get_bool(i))
  }
  debug_inspect(flag_values, content="[true, false, true, true]")
  let groups = root.read_list(2)
  let group_values : Array[String] = []
  for i = 0; i < groups.length(); i = i + 1 {
    let group = groups.get_pointer(i).as_list()
    let item_values : Array[Int32] = []
    for j = 0; j < group.length(); j = j + 1 {
      let item = group.get_struct(j)
      item_values.push(item.read_int32(0))
    }
    group_values.push("\{Repr(item_values)}")
  }
  debug_inspect(group_values, content="[\"[1, -2]\", \"[3]\"]")
}

///|
test "difficult_deeplist" {
  let bytes = difficult_deeplist_fixture
  let root = decode_difficult_root(bytes)
  inspect(root.read_text(0), content="deep2")
  let rows = root.read_list(1)
  let row_values : Array[String] = []
  for i = 0; i < rows.length(); i = i + 1 {
    let row = rows.get_pointer(i).as_list()
    let items : Array[String] = []
    for j = 0; j < row.length(); j = j + 1 {
      let item = row.get_struct(j)
      items.push("\{item.read_int32(0)}:\{item.read_text(0)}")
    }
    row_values.push("\{Repr(items)}")
  }
  debug_inspect(
    row_values,
    content="[\"[\\\"1:a\\\", \\\"2:b\\\"]\", \"[\\\"-3:c\\\"]\"]",
  )
  let masks = root.read_list(2)
  let mask_values : Array[String] = []
  for i = 0; i < masks.length(); i = i + 1 {
    let mask = masks.get_pointer(i).as_list()
    let values : Array[Bool] = []
    for j = 0; j < mask.length(); j = j + 1 {
      values.push(mask.get_bool(j))
    }
    mask_values.push("\{Repr(values)}")
  }
  debug_inspect(
    mask_values,
    content="[\"[true, false]\", \"[false, true, true]\"]",
  )
}

///|
test "difficult_mixed" {
  let bytes = difficult_mixed_fixture
  let root = decode_difficult_root(bytes)
  inspect(root.read_text(0), content="mix")
  let items = root.read_list(1)
  let item_values : Array[String] = []
  for i = 0; i < items.length(); i = i + 1 {
    let item = items.get_struct(i)
    let values = item.read_list(1)
    let value_values : Array[Int32] = []
    for j = 0; j < values.length(); j = j + 1 {
      value_values.push(values.get_int16(j).to_int())
    }
    let child = item.read_pointer(2).as_struct()
    let children = item.read_list(3)
    item_values.push(
      "\{item.read_text(0)}:\{Repr(value_values)}:" +
      "\{child.read_int32(0)}:\{child.read_text(0)}:" +
      "\{children.length()}",
    )
  }
  debug_inspect(item_values, content="[\"m1:[1]:1:x:0\", \"m2:[-1, 2]:2:y:1\"]")
  let extras = root.read_list(2)
  let extra_values : Array[String] = []
  for i = 0; i < extras.length(); i = i + 1 {
    let extra = extras.get_pointer(i).as_list()
    let bytes : Array[Int32] = []
    for j = 0; j < extra.length(); j = j + 1 {
      bytes.push(extra.get_uint8(j).to_int())
    }
    extra_values.push("\{Repr(bytes)}")
  }
  debug_inspect(extra_values, content="[\"[1, 2, 3]\", \"[255]\"]")
}
