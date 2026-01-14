///|
test "parse_empty_single_segment" {
  let msg = @capnp.parse_message(empty_single_segment_message()[:])
  assert_eq(msg.segments.length(), 1)
  assert_eq(msg.segments[0].data.length(), 0)
}

///|
test "parse_single_segment" {
  let msg = @capnp.parse_message(single_segment_message()[:])
  assert_eq(msg.segments.length(), 1)
  assert_bytes_eq(msg.segments[0].data.to_bytes(), incrementing_data_8())
}

///|
test "parse_two_segments" {
  let msg = @capnp.parse_message(two_segment_message()[:])
  assert_eq(msg.segments.length(), 2)
  assert_bytes_eq(msg.segments[0].data.to_bytes(), incrementing_data_8())
  assert_bytes_eq(msg.segments[1].data.to_bytes(), incrementing_data_8())
}

///|
test "parse_invalid_streams" {
  let cases = [
    incomplete_segment_count_message(),
    incomplete_segment_size_message(),
    missing_segment_data_message(),
    missing_segment_size_message(),
    missing_segment_size_padding_message(),
  ]
  for data in cases {
    let result : Result[@capnp.Message, Error] = try? @capnp.parse_message(
      data[:],
    )
    guard result is Err(_) else { fail("expected parse failure") }
  }
}

///|
test "encode_empty_single_segment" {
  let bytes = empty_single_segment_message()
  let segment = @capnp.Segment::{ id: 0, data: bytes[8:8] }
  let msg = @capnp.Message::{ segments: [segment] }
  let encoded = @capnp.encode_message(msg)
  assert_bytes_eq(encoded, empty_single_segment_message())
}

///|
test "encode_single_segment" {
  let data = incrementing_data_8()
  let segment = @capnp.Segment::{ id: 0, data: data[:] }
  let msg = @capnp.Message::{ segments: [segment] }
  let encoded = @capnp.encode_message(msg)
  assert_bytes_eq(encoded, single_segment_message())
}

///|
test "encode_two_segments" {
  let data = incrementing_data_8()
  let segment0 = @capnp.Segment::{ id: 0, data: data[:] }
  let segment1 = @capnp.Segment::{ id: 1, data: data[:] }
  let msg = @capnp.Message::{ segments: [segment0, segment1] }
  let encoded = @capnp.encode_message(msg)
  assert_bytes_eq(encoded, two_segment_message())
}
