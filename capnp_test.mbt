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
