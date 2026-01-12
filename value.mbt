///|
pub enum CapValue {
  Void
  Bool(Bool)
  Int8(Int16)
  Int16(Int16)
  Int32(Int)
  Int64(Int64)
  UInt8(Byte)
  UInt16(UInt16)
  UInt32(UInt)
  UInt64(UInt64)
  Float32(Float)
  Float64(Double)
  Text(String)
  Data(Bytes)
  Enum(UInt16)
  Struct(CapStruct)
  List(CapList)
}

pub struct CapStruct {
  data : BytesView
  pointers : ArrayView[CapValue]
}

pub struct CapList {
  element_type : ListElementKind
  values : Array[CapValue]
}

pub enum ListElementKind {
  Void
  Bit1
  Byte1
  Byte2
  Byte4
  Byte8
  Pointer
  Composite
}
