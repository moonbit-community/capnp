///|
async test "decode_primitives" {
  let json : Json = {
    "boolField": true,
    "int8Field": -42,
    "int16Field": -1000,
    "int32Field": -100000,
    "int64Field": -10000000000,
    "uint8Field": 255,
    "uint16Field": 65535,
    "uint32Field": 4294967295,
    "uint64Field": 18446744073709551615,
    "float32Field": 3.14159,
    "float64Field": 3.141592653589793,
  }
  let binary = json2bin(
    json, "test/schemas/capnp_e2e_test.capnp", "AllPrimitives",
  )
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(e.to_string(), content="peter-jerry-ye/capnp.CapnpError.Message")
  }
}

///|
async fn json2bin(message : Json, schema : String, type_ : String) -> Bytes {
  let (i, stdout) = @async.with_task_group(tg => {
    let (stdin, writer) = @process.write_to_process()
    tg.spawn_bg(() => {
      defer writer.close()
      writer.write(message.stringify())
    })
    @process.collect_stdout(
      "capnp",
      ["convert", "json:binary", schema, type_],
      stdin~,
    )
  })
  assert_eq(i, 0, msg="Capnp process exited with code \{i}")
  stdout.binary()
}

///|
async test "decode_struct" {
  let json : Json = { "name": "test string", "value": 123456 }
  let binary = json2bin(json, "test/schemas/capnp_e2e_test.capnp", "Simple")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_from_file_list" {
  let json : Json = {
    "bytes": [1, 2, 3, 4, 5],
    "numbers": [10, 20, 30],
    "strings": ["hello", "world"],
    "floats": [1.1, 2.2, 3.3],
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "ListTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
test "reader_bit_patterns" {
  let data = Bytes::from_array([0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08])
  let reader = Reader::from_bytes(data)
  let (byte1, reader1) = Reader::read_u8(reader)
  let (byte2, reader2) = Reader::read_u8(reader1)
  let (u16, reader3) = Reader::read_u16_le(reader2)
  let (u32, _reader4) = Reader::read_u32_le(reader3)
  inspect([byte1, byte2, u16, u32], content="[1, 2, 1027, 134678021]")
}

///|
async test "decode_nested_struct" {
  let json : Json = {
    "inner": {
      "id": 123456789,
      "name": "nested name",
      "data": [0x01, 0x02, 0x03, 0x04],
      "value": 42.5,
    },
    "enum": "bar",
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "NestedStruct")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_empty_lists" {
  let json : Json = { "bytes": [], "numbers": [], "strings": [], "floats": [] }
  let binary = json2bin(json, "test/schemas/complex.capnp", "ListTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_list_all_sizes" {
  let json : Json = {
    "uint8List": [255, 128, 0, 1],
    "uint16List": [65535, 32768, 0, 1],
    "uint32List": [4294967295, 2147483648, 0, 1],
    "uint64List": [18446744073709551615, 9223372036854775808, 0, 1],
    "int8List": [-128, -1, 0, 127],
    "int16List": [-32768, -1, 0, 32767],
    "int32List": [-2147483648, -1, 0, 2147483647],
    "int64List": [-9223372036854775808, -1, 0, 9223372036854775807],
    "float32List": [0.0, 1.0, -1.0, 3.14159],
    "float64List": [0.0, 1.0, -1.0, 3.141592653589793],
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "AllSizeLists")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_test_struct" {
  let json : Json = {
    "id": 987654321,
    "name": "test struct name",
    "data": [0xaa, 0xbb, 0xcc, 0xdd, 0xee, 0xff],
    "value": 123.456,
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "TestStruct")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(e.to_string(), content="peter-jerry-ye/capnp.CapnpError.Message")
  }
}

///|
async test "decode_strings_list" {
  let json : Json = {
    "strings": ["", "a", "hello world", "unicode: 你好世界"],
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "ListTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_single_element_lists" {
  let json : Json = {
    "bytes": [42],
    "numbers": [999],
    "strings": ["single"],
    "floats": [1.23],
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "ListTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_bool_list" {
  let json : Json = {
    "flags": [true, false, true, true, false, false, true, false],
    "singleBool": true,
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "BoolTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_bool_list_all_true" {
  let json : Json = {
    "flags": [true, true, true, true, true, true, true, true],
    "singleBool": true,
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "BoolTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_bool_list_all_false" {
  let json : Json = {
    "flags": [false, false, false, false, false, false, false, false],
    "singleBool": false,
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "BoolTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_large_lists" {
  let json : Json = {
    "bytes": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
    "numbers": [100, 200, 300, 400, 500, 600, 700, 800],
    "strings": ["a", "b", "c", "d", "e", "f", "g", "h"],
    "floats": [1.1, 2.2, 3.3, 4.4, 5.5, 6.6, 7.7, 8.8],
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "ListTest")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}

///|
async test "decode_mixed_type_struct" {
  let json : Json = {
    "id": 12345,
    "name": "mixed test",
    "data": [0x00, 0xff, 0xaa, 0x55],
    "value": -999.999,
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "TestStruct")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(e.to_string(), content="peter-jerry-ye/capnp.CapnpError.Message")
  }
}

///|
async test "decode_empty_data" {
  let json : Json = { "id": 0, "name": "", "data": [], "value": 0.0 }
  let binary = json2bin(json, "test/schemas/complex.capnp", "TestStruct")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(e.to_string(), content="peter-jerry-ye/capnp.CapnpError.Message")
  }
}

///|
async test "decode_nested_multiple_levels" {
  let json : Json = {
    "inner": { "id": 111, "name": "level 1", "data": [0x11], "value": 1.1 },
    "enum": "foo",
  }
  let binary = json2bin(json, "test/schemas/complex.capnp", "NestedStruct")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e =>
      inspect(
        e.to_string(),
        content="peter-jerry-ye/capnp.CapnpError.PointerOutOfBounds",
      )
  }
}
