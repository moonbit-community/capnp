///|
pub struct Segment {
  id : UInt
  data : BytesView
}

pub struct Message {
  segments : Array[Segment]
}

pub type SegmentResult = Result[Message, CapnpError]

pub fn parse_message(data : BytesView) -> SegmentResult {
  if data.length() < 4 {
    return Err(CapnpError::Message("Message too short"))
  }
  
  let segment_count = read_uint32(data, 0).to_int() + 1
  
  let mut offset = 4
  let segment_sizes = Array::make(segment_count, 0)
  
  for i = 0; i < segment_count; i = i + 1 {
    if offset + 4 > data.length() {
      return Err(CapnpError::Message("Incomplete segment table"))
    }
    
    let size = read_uint32(data, offset).to_int()
    segment_sizes[i] = size
    offset = offset + 4
  }
  
  let padding = (offset % 8)
  offset = offset + padding
  
  let segments = []
  
  for i = 0; i < segment_count; i = i + 1 {
    let size = segment_sizes[i]
    if offset + size * 8 > data.length() {
      return Err(CapnpError::Message("Incomplete segment data"))
    }
    
    let segment_data = try! data[offset : offset + size * 8]
    let segment_id = i.to_uint64().to_uint()
    let seg = Segment::{ id: segment_id, data: segment_data }
    segments.push(seg)
    offset = offset + size * 8
  }
  
  Ok(Message::{ segments: segments })
}

pub fn encode_message(message : Message) -> Bytes {
  let segment_count = message.segments.length()
  let segment_count_uint = (segment_count - 1).to_uint64().to_uint()
  
  let buffer = @buffer.new()
  
  let _ = write_uint32(buffer, segment_count_uint)
  
  for seg in message.segments {
    let size = seg.data.length() / 8
    let size_uint = size.to_uint64().to_uint()
    let _ = write_uint32(buffer, size_uint)
  }
  
  let padding_needed = (4 + segment_count * 4) % 8
  for i = 0; i < padding_needed; i = i + 1 {
    let _ = write_uint8(buffer, 0)
  }
  
  for seg in message.segments {
    let _ = write_bytesview(buffer, seg.data)
  }
  
  buffer.to_bytes()
}

pub fn write_bytesview(buffer : @buffer.Buffer, data : BytesView) -> Unit {
  for i = 0; i < data.length(); i = i + 1 {
    buffer.write_byte(data[i])
  }
}

pub fn write_uint32(buffer : @buffer.Buffer, value : UInt) -> Unit {
  buffer.write_byte((value & 0xff).to_uint64().to_byte())
  buffer.write_byte(((value >> 8) & 0xff).to_uint64().to_byte())
  buffer.write_byte(((value >> 16) & 0xff).to_uint64().to_byte())
  buffer.write_byte(((value >> 24) & 0xff).to_uint64().to_byte())
}

pub fn write_uint8(buffer : @buffer.Buffer, value : Int) -> Unit {
  buffer.write_byte((value & 0xff).to_uint64().to_byte())
}
