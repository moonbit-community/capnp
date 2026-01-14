///|
pub fn read_bool(data : BytesView, bit_offset : Int) -> Bool {
  let byte_idx = bit_offset / 8
  let bit_idx = bit_offset % 8
  let byte_value = data[byte_idx]
  ((byte_value >> bit_idx) & 1) != 0
}

///|
pub fn read_int8(data : BytesView, offset : Int) -> Int16 {
  let raw = data[offset].to_int()
  let signed = if raw >= 128 { raw - 256 } else { raw }
  Int16::from_int(signed)
}

///|
pub fn read_uint8(data : BytesView, offset : Int) -> Byte {
  data[offset]
}

///|
pub fn read_int16(data : BytesView, offset : Int) -> Int16 {
  let low = Int16::from_byte(data[offset])
  let high = Int16::from_byte(data[offset + 1])
  low | (high << 8)
}

///|
pub fn read_uint16(data : BytesView, offset : Int) -> UInt16 {
  let low = data[offset].to_uint16()
  let high = data[offset + 1].to_uint16()
  low | (high << 8)
}

///|
pub fn read_int32(data : BytesView, offset : Int) -> Int {
  let b0 = data[offset].to_int()
  let b1 = data[offset + 1].to_int()
  let b2 = data[offset + 2].to_int()
  let b3 = data[offset + 3].to_int()
  b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
}

///|
pub fn read_uint32(data : BytesView, offset : Int) -> UInt {
  let b0 = data[offset].to_uint64().to_uint()
  let b1 = data[offset + 1].to_uint64().to_uint()
  let b2 = data[offset + 2].to_uint64().to_uint()
  let b3 = data[offset + 3].to_uint64().to_uint()
  b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
}

///|
pub fn read_int64(data : BytesView, offset : Int) -> Int64 {
  let b0 = data[offset].to_int64()
  let b1 = data[offset + 1].to_int64()
  let b2 = data[offset + 2].to_int64()
  let b3 = data[offset + 3].to_int64()
  let b4 = data[offset + 4].to_int64()
  let b5 = data[offset + 5].to_int64()
  let b6 = data[offset + 6].to_int64()
  let b7 = data[offset + 7].to_int64()
  b0 |
  (b1 << 8) |
  (b2 << 16) |
  (b3 << 24) |
  (b4 << 32) |
  (b5 << 40) |
  (b6 << 48) |
  (b7 << 56)
}

///|
pub fn read_uint64(data : BytesView, offset : Int) -> UInt64 {
  let b0 = data[offset].to_uint64()
  let b1 = data[offset + 1].to_uint64()
  let b2 = data[offset + 2].to_uint64()
  let b3 = data[offset + 3].to_uint64()
  let b4 = data[offset + 4].to_uint64()
  let b5 = data[offset + 5].to_uint64()
  let b6 = data[offset + 6].to_uint64()
  let b7 = data[offset + 7].to_uint64()
  b0 |
  (b1 << 8) |
  (b2 << 16) |
  (b3 << 24) |
  (b4 << 32) |
  (b5 << 40) |
  (b6 << 48) |
  (b7 << 56)
}

///|
pub fn read_float32(data : BytesView, offset : Int) -> Float {
  let bits = read_uint32(data, offset)
  Float::reinterpret_from_uint(bits)
}

///|
pub fn read_float64(data : BytesView, offset : Int) -> Double {
  let bits = read_uint64(data, offset)
  bits.reinterpret_as_double()
}

///|
pub fn read_pointer(data : BytesView, offset : Int) -> UInt64 {
  read_uint64(data, offset)
}

///|
fn write_u8_le(data : Array[Byte], offset : Int, value : UInt) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
}

///|
fn write_i8_le(data : Array[Byte], offset : Int, value : Int) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
}

///|
fn write_u16_le(data : Array[Byte], offset : Int, value : UInt16) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
}

///|
fn write_i16_le(data : Array[Byte], offset : Int, value : Int16) -> Unit {
  let v = value.reinterpret_as_uint16()
  write_u16_le(data, offset, v)
}

///|
fn write_u32_le(data : Array[Byte], offset : Int, value : UInt) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
  data[offset + 2] = ((value >> 16) & 0xff).to_uint64().to_byte()
  data[offset + 3] = ((value >> 24) & 0xff).to_uint64().to_byte()
}

///|
fn write_i32_le(data : Array[Byte], offset : Int, value : Int) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
  data[offset + 2] = ((value >> 16) & 0xff).to_uint64().to_byte()
  data[offset + 3] = ((value >> 24) & 0xff).to_uint64().to_byte()
}

///|
fn write_u64_le(data : Array[Byte], offset : Int, value : UInt64) -> Unit {
  data[offset] = (value & 0xff).to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_byte()
  data[offset + 2] = ((value >> 16) & 0xff).to_byte()
  data[offset + 3] = ((value >> 24) & 0xff).to_byte()
  data[offset + 4] = ((value >> 32) & 0xff).to_byte()
  data[offset + 5] = ((value >> 40) & 0xff).to_byte()
  data[offset + 6] = ((value >> 48) & 0xff).to_byte()
  data[offset + 7] = ((value >> 56) & 0xff).to_byte()
}

///|
fn write_i64_le(data : Array[Byte], offset : Int, value : Int64) -> Unit {
  let v = value.reinterpret_as_uint64()
  write_u64_le(data, offset, v)
}

///|
fn write_f32_le(data : Array[Byte], offset : Int, value : Float) -> Unit {
  let bits = value.reinterpret_as_uint()
  write_u32_le(data, offset, bits)
}

///|
fn write_f64_le(data : Array[Byte], offset : Int, value : Double) -> Unit {
  let bits = value.reinterpret_as_uint64()
  write_u64_le(data, offset, bits)
}
