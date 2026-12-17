///|
priv struct Segment {
  data : BytesView
}

///|
struct Message {
  segments : Array[Segment]
}

///|
const MAX_STREAM_SEGMENTS : Int32 = 512

///|
pub fn Message::parse(data : BytesView) -> Message raise CapnpError {
  if data.length() < 4 {
    raise CapnpError::Message("Message too short")
  }
  let segment_count = read_uint32(data, 0).reinterpret_as_int() + 1
  if segment_count <= 0 || segment_count > MAX_STREAM_SEGMENTS {
    raise CapnpError::Message("Invalid segment count")
  }
  let mut offset = 4
  let segment_sizes = Array::make(segment_count, 0)
  for i = 0; i < segment_count; i = i + 1 {
    if offset + 4 > data.length() {
      raise CapnpError::Message("Incomplete segment table")
    }
    let size = read_uint32(data, offset).reinterpret_as_int()
    if size < 0 {
      raise CapnpError::Message("Invalid segment size")
    }
    segment_sizes[i] = size
    offset = offset + 4
  }
  let rem = offset % 8
  let padding = if rem == 0 { 0 } else { 8 - rem }
  offset = offset + padding
  let segments : Array[Segment] = []
  for i = 0; i < segment_count; i = i + 1 {
    let size = segment_sizes[i]
    let byte_len = size * 8
    if offset + byte_len > data.length() {
      raise CapnpError::Message("Incomplete segment data")
    }
    let segment_data = data[offset:offset + byte_len]
    segments.push(Segment::{ data: segment_data, })
    offset = offset + byte_len
  }
  Message::{ segments, }
}

///|
pub fn[T : IOReader] Message::read_from(reader : T) -> Message raise {
  let header = read_exact_bytes(reader, 4)
  let segment_count = read_uint32(header[:], 0).reinterpret_as_int() + 1
  if segment_count <= 0 || segment_count > MAX_STREAM_SEGMENTS {
    raise CapnpError::Message("Invalid segment count")
  }
  let table = read_exact_bytes(reader, segment_count * 4)
  let segment_sizes = Array::make(segment_count, 0)
  let mut offset = 0
  for i = 0; i < segment_count; i = i + 1 {
    let size = read_uint32(table[:], offset).reinterpret_as_int()
    if size < 0 {
      raise CapnpError::Message("Invalid segment size")
    }
    segment_sizes[i] = size
    offset = offset + 4
  }
  let table_size = 4 + segment_count * 4
  let rem = table_size % 8
  let padding = if rem == 0 { 0 } else { 8 - rem }
  if padding > 0 {
    let _ = read_exact_bytes(reader, padding)
  }
  let segments : Array[Segment] = []
  for i = 0; i < segment_count; i = i + 1 {
    let size = segment_sizes[i]
    let byte_len = size * 8
    let segment_bytes = read_exact_bytes(reader, byte_len)
    segments.push(Segment::{ data: segment_bytes[:], })
  }
  Message::{ segments, }
}

///|
pub fn Message::encode(self : Message) -> Bytes {
  let segment_count = self.segments.length()
  let buffer = @buffer.Buffer()
  let segment_count_uint = (segment_count - 1).to_uint64().to_uint()
  buffer.write_uint_le(segment_count_uint)
  for seg in self.segments {
    let size = seg.data.length() / 8
    let size_uint = size.to_uint64().to_uint()
    buffer.write_uint_le(size_uint)
  }
  let offset = 4 + segment_count * 4
  let rem = offset % 8
  let padding = if rem == 0 { 0 } else { 8 - rem }
  for _i = 0; _i < padding; _i = _i + 1 {
    buffer.write_byte(0)
  }
  for seg in self.segments {
    buffer.write_bytesview(seg.data)
  }
  buffer.to_bytes()
}

///|
pub fn[T : IOWriter] Message::write_to(
  self : Message,
  writer : T,
) -> Unit raise {
  let bytes = Message::encode(self)
  writer.write(bytes[:])
}

///|
fn Message::segment_count(self : Message) -> Int32 {
  self.segments.length()
}

///|
fn Message::segment_at(self : Message, index : Int32) -> Segment {
  self.segments[index]
}

///|
fn Message::from_segments(segments : Array[Segment]) -> Message {
  Message::{ segments, }
}

///|
fn[T : IOReader] read_exact_bytes(reader : T, length : Int32) -> Bytes raise {
  if length <= 0 {
    return Bytes::from_array([])
  }
  let buffer = FixedArray::make(length, (0 : Byte))
  let mut offset = 0
  while offset < length {
    let remaining = length - offset
    let read_len = reader.read(buffer, offset~, max_length=remaining)
    match read_len {
      Some(count) =>
        if count <= 0 {
          raise CapnpError::Message("Unexpected EOF")
        } else {
          offset = offset + count
        }
      None => raise CapnpError::Message("Unexpected EOF")
    }
  }
  Bytes::from_array(Array::from_fixed_array(buffer))
}
