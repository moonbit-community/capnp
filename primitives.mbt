///|
pub fn read_bool(data : BytesView, bit_offset : Int) -> Bool {
  let byte_idx = bit_offset / 8
  let bit_idx = bit_offset % 8
  let byte_value = data[byte_idx]
  ((byte_value >> bit_idx) & 1) != 0
}

///|
pub fn read_int8(data : BytesView, offset : Int) -> Int16 {
  Int16::from_byte(data[offset])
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
  Float::from_uint(bits)
}

///|
pub fn read_float64(data : BytesView, offset : Int) -> Double {
  let bits = read_uint64(data, offset)
  bits.to_double()
}

///|
pub fn read_pointer(data : BytesView, offset : Int) -> UInt {
  let b0 = data[offset].to_uint64().to_uint()
  let b1 = data[offset + 1].to_uint64().to_uint()
  let b2 = data[offset + 2].to_uint64().to_uint()
  let b3 = data[offset + 3].to_uint64().to_uint()
  let b4 = data[offset + 4].to_uint64().to_uint()
  let b5 = data[offset + 5].to_uint64().to_uint()
  let b6 = data[offset + 6].to_uint64().to_uint()
  let b7 = data[offset + 7].to_uint64().to_uint()
  b0 |
  (b1 << 8) |
  (b2 << 16) |
  (b3 << 24) |
  (b4 << 32) |
  (b5 << 40) |
  (b6 << 48) |
  (b7 << 56)
}
