@0xbf2b064640e27a36;

struct TestStruct {
  id @0 :UInt64;
  name @1 :Text;
  data @2 :Data;
  value @3 :Float64;
}

enum TestEnum {
  foo @0;
  bar @1;
  baz @2;
}

struct NestedStruct {
  inner @0 :TestStruct;
  enum @1 :TestEnum;
}

struct ListTest {
  bytes @0 :List(UInt8);
  numbers @1 :List(Int32);
  strings @2 :List(Text);
  floats @3 :List(Float64);
}

struct AllSizeLists {
  uint8List @0 :List(UInt8);
  uint16List @1 :List(UInt16);
  uint32List @2 :List(UInt32);
  uint64List @3 :List(UInt64);
  int8List @4 :List(Int8);
  int16List @5 :List(Int16);
  int32List @6 :List(Int32);
  int64List @7 :List(Int64);
  float32List @8 :List(Float32);
  float64List @9 :List(Float64);
}

struct BoolTest {
  flags @0 :List(Bool);
  singleBool @1 :Bool;
}
