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
