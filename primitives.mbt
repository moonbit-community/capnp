///|
fn read_bool(data : BytesView, bit_offset : Int32) -> Bool {
  let byte_idx = bit_offset / 8
  let bit_idx = bit_offset % 8
  let view = data[byte_idx:byte_idx + 1]
  match view {
    [u8be(byte_value)] => ((byte_value >> bit_idx) & 1) != 0
    _ => false
  }
}

///|
fn read_int8(data : BytesView, offset : Int32) -> Int16 {
  let view = data[offset:offset + 1]
  match view {
    [u8be(raw)] => {
      let raw_int = raw.reinterpret_as_int()
      let signed = if raw_int >= 128 { raw_int - 256 } else { raw_int }
      Int16::from_int(signed)
    }
    _ => Int16::from_int(0)
  }
}

///|
fn read_uint8(data : BytesView, offset : Int32) -> Byte {
  let view = data[offset:offset + 1]
  match view {
    [u8be(raw)] => raw.to_byte()
    _ => (0 : Byte)
  }
}

///|
fn read_int16(data : BytesView, offset : Int32) -> Int16 {
  let view = data[offset:offset + 2]
  match view {
    [i16le(value)] => Int16::from_int(value)
    _ => Int16::from_int(0)
  }
}

///|
fn read_uint16(data : BytesView, offset : Int32) -> UInt16 {
  let view = data[offset:offset + 2]
  match view {
    [u16le(value)] => value.to_uint16()
    _ => (0 : UInt16)
  }
}

///|
fn read_int32(data : BytesView, offset : Int32) -> Int32 {
  let view = data[offset:offset + 4]
  match view {
    [i32le(value)] => value
    _ => 0
  }
}

///|
fn read_uint32(data : BytesView, offset : Int32) -> UInt32 {
  let view = data[offset:offset + 4]
  match view {
    [u32le(value)] => value
    _ => 0
  }
}

///|
fn read_int64(data : BytesView, offset : Int32) -> Int64 {
  let view = data[offset:offset + 8]
  match view {
    [i64le(value)] => value
    _ => 0L
  }
}

///|
fn read_uint64(data : BytesView, offset : Int32) -> UInt64 {
  let view = data[offset:offset + 8]
  match view {
    [u64le(value)] => value
    _ => 0UL
  }
}

///|
fn read_float32(data : BytesView, offset : Int32) -> Float {
  let bits = read_uint32(data, offset)
  Float::reinterpret_from_uint(bits)
}

///|
fn read_float64(data : BytesView, offset : Int32) -> Double {
  let bits = read_uint64(data, offset)
  bits.reinterpret_as_double()
}

///|
fn read_pointer(data : BytesView, offset : Int32) -> UInt64 {
  read_uint64(data, offset)
}

///|
fn write_u8_le(data : FixedArray[Byte], offset : Int32, value : UInt32) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
}

///|
fn write_i8_le(data : FixedArray[Byte], offset : Int32, value : Int32) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
}

///|
fn write_u16_le(
  data : FixedArray[Byte],
  offset : Int32,
  value : UInt16,
) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
}

///|
fn write_i16_le(data : FixedArray[Byte], offset : Int32, value : Int16) -> Unit {
  let v = value.reinterpret_as_uint16()
  write_u16_le(data, offset, v)
}

///|
fn write_u32_le(
  data : FixedArray[Byte],
  offset : Int32,
  value : UInt32,
) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
  data[offset + 2] = ((value >> 16) & 0xff).to_uint64().to_byte()
  data[offset + 3] = ((value >> 24) & 0xff).to_uint64().to_byte()
}

///|
fn write_i32_le(data : FixedArray[Byte], offset : Int32, value : Int32) -> Unit {
  data[offset] = (value & 0xff).to_uint64().to_byte()
  data[offset + 1] = ((value >> 8) & 0xff).to_uint64().to_byte()
  data[offset + 2] = ((value >> 16) & 0xff).to_uint64().to_byte()
  data[offset + 3] = ((value >> 24) & 0xff).to_uint64().to_byte()
}

///|
fn write_u64_le(
  data : FixedArray[Byte],
  offset : Int32,
  value : UInt64,
) -> Unit {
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
fn write_i64_le(data : FixedArray[Byte], offset : Int32, value : Int64) -> Unit {
  let v = value.reinterpret_as_uint64()
  write_u64_le(data, offset, v)
}

///|
fn write_f32_le(data : FixedArray[Byte], offset : Int32, value : Float) -> Unit {
  let bits = value.reinterpret_as_uint()
  write_u32_le(data, offset, bits)
}

///|
fn write_f64_le(
  data : FixedArray[Byte],
  offset : Int32,
  value : Double,
) -> Unit {
  let bits = value.reinterpret_as_uint64()
  write_u64_le(data, offset, bits)
}
