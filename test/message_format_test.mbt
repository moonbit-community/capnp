///|
test "roundtrip_empty_single_segment" {
  let bytes = empty_single_segment_message()
  let msg = @capnp.Message::parse(bytes[:])
  let encoded = msg.encode()
  assert_bytes_eq(encoded, bytes)
}

///|
test "roundtrip_single_segment" {
  let bytes = single_segment_message()
  let msg = @capnp.Message::parse(bytes[:])
  let encoded = msg.encode()
  assert_bytes_eq(encoded, bytes)
}

///|
test "roundtrip_two_segments" {
  let bytes = two_segment_message()
  let msg = @capnp.Message::parse(bytes[:])
  let encoded = msg.encode()
  assert_bytes_eq(encoded, bytes)
}

///|
test "parse_invalid_streams" {
  let cases = [
    empty_stream_message(),
    incomplete_segment_count_message(),
    incomplete_segment_size_message(),
    missing_segment_data_message(),
    missing_segment_size_message(),
    missing_segment_size_padding_message(),
    two_segment_missing_padding_message(),
    http_request_message(),
    max_segment_message(),
  ]
  for data in cases {
    let result : Result[@capnp.Message, Error] = try? @capnp.Message::parse(
      data[:],
    )
    guard result is Err(_) else { fail("expected parse failure") }
  }
}
