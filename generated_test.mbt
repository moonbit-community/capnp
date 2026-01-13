///|
/// Auto-generated test cases from Python fixtures
/// Category: simple, middle, difficult

///|
/// ===========================================
/// SIMPLE TESTS
/// ===========================================

///|
/// Test all primitive types with boundary values
test "primitives_all_types" {
  let binary = base64_decode("AAAAAAcAAAAAAAAABgAAAAHWGPxgef7/ABz0q/3/////AP//////////////"\n    + "////0A9JQAAAAAAYLURU+yEJQA==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test simple struct with text and int64 fields
test "simple_struct" {
  let binary = base64_decode("AAAAAAUAAAAAAAAAAQABAEDiAQAAAAAAAQAAAGIAAAB0ZXN0IHN0cmluZwAA"\n    + "AAAA")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test all primitive types with zero values
test "zero_values" {
  let binary = base64_decode("AAAAAAcAAAAAAAAABgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"\n    + "AAAAAAAAAAAAAAAAAAAAAAAAAA==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// ===========================================
/// MIDDLE TESTS
/// ===========================================

///|
/// Test list of uint8 (byte1) elements
test "list_of_uint8" {
  let binary = base64_decode("AAAAAAYAAAAAAAAAAAAEAA0AAAAqAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"\n    + "AAAAAQIDBAUAAAA=")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test list of int32 (byte4) elements
test "list_of_int32" {
  let binary = base64_decode("AAAAAAcAAAAAAAAAAAAEAAAAAAAAAAAACQAAABwAAAAAAAAAAAAAAAAAAAAA"\n    + "AAAACgAAABQAAAAeAAAAAAAAAA==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test list of Text (pointer) elements
test "list_of_text" {
  let binary = base64_decode("AAAAAAkAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAFAAAAFgAAAAAAAAAA"\n    + "AAAABQAAADIAAAAFAAAAMgAAAGhlbGxvAAAAd29ybGQAAAA=")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test list of float64 (byte8) elements
test "list_of_float64" {
  let binary = base64_decode("AAAAAAgAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEAAAAd"\n    + "AAAAmpmZmZmZ8T+amZmZmZkBQGZmZmZmZgpA")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test nested struct with enum field
test "nested_struct" {
  let binary = base64_decode("AAAAAAoAAAAAAAAAAQABAAEAAAAAAAAAAAAAAAIAAgAVzVsHAAAAAAAAAAAA"\n    + "QEVABQAAAGIAAAAJAAAAIgAAAG5lc3RlZCBuYW1lAAAAAAABAgMEAAAAAA==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// ===========================================
/// DIFFICULT TESTS
/// ===========================================

///|
/// Test empty lists of all element types
test "empty_lists_all" {
  let binary = base64_decode("AAAAAAUAAAAAAAAAAAAEAA0AAAACAAAACQAAAAQAAAAFAAAABgAAAAEAAAAF"\n    + "AAAA")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test single element lists
test "single_element_lists" {
  let binary = base64_decode("AAAAAAoAAAAAAAAAAAAEAA0AAAAKAAAADQAAAAwAAAANAAAADgAAABEAAAAN"\n    + "AAAAKgAAAAAAAADnAwAAAAAAAAEAAAA6AAAAc2luZ2xlAACuR+F6FK7zPw==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test Unicode strings including empty and multi-byte characters
test "unicode_strings" {
  let binary = base64_decode("AAAAABAAAAAAAAAAAAAEAAAAAAAAAAAAAAAAAAAAAAAFAAAAJgAAAAAAAAAA"\n    + "AAAADQAAAAoAAAANAAAAEgAAAA0AAABiAAAAEQAAALIAAAAAAAAAAAAAAGEA"\n    + "AAAAAAAAaGVsbG8gd29ybGQAAAAAAHVuaWNvZGU6IOS9oOWlveS4lueVjAAA"\n    + "AA==")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test boolean list (bit1) with mixed values
test "bool_list_mixed" {
  let binary = base64_decode(
    "AAAAAAQAAAAAAAAAAQABAAEAAAAAAAAAAQAAAEEAAABNAAAAAAAAAA==",
  )
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test large lists with 8-16 elements
test "large_lists" {
  let binary = base64_decode("AAAAACMAAAAAAAAAAAAEAA0AAACCAAAAEQAAAEQAAAAdAAAARgAAAFkAAABF"\n    + "AAAAAQIDBAUGBwgJCgsMDQ4PEGQAAADIAAAALAEAAJABAAD0AQAAWAIAALwC"\n    + "AAAgAwAAHQAAABIAAAAdAAAAEgAAAB0AAAASAAAAHQAAABIAAAAdAAAAEgAA"\n    + "AB0AAAASAAAAHQAAABIAAAAdAAAAEgAAAGEAAAAAAAAAYgAAAAAAAABjAAAA"\n    + "AAAAAGQAAAAAAAAAZQAAAAAAAABmAAAAAAAAAGcAAAAAAAAAaAAAAAAAAACa"\n    + "mZmZmZnxP5qZmZmZmQFAZmZmZmZmCkCamZmZmZkRQAAAAAAAABZAZmZmZmZm"\n    + "GkDNzMzMzMweQJqZmZmZmSFA")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}

///|
/// Test empty data blob and empty string
test "empty_data_blob" {
  let binary = base64_decode("AAAAAAYAAAAAAAAAAgACAAAAAAAAAAAAAAAAAAAAAAAFAAAACgAAAAUAAAAC"\n    + "AAAAAAAAAAAAAAA=")
  let msg = parse_message(binary)
  let decoder = Decoder::new(msg)
  try {
    let val = Decoder::decode_root(decoder)
    inspect(val)
  } catch {
    e => inspect(e.to_string())
  }
}
