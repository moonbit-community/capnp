@0xd2a93f0c1a851ddb;

struct SimpleBool {
  flag @0 :Bool;
}

struct SimpleInt32 {
  value @0 :Int32;
}

struct SimpleUInt64 {
  value @0 :UInt64;
}

struct SimpleFloat64 {
  value @0 :Float64;
}

struct SimpleText {
  value @0 :Text;
}

struct SimpleBytes {
  value @0 :List(UInt8);
}

struct ChildText {
  value @0 :Int32;
  label @1 :Text;
}

struct MediumRoot {
  name @0 :Text;
  values @1 :List(Int16);
  child @2 :ChildText;
  children @3 :List(ChildText);
}

struct MediumListRoot {
  items @0 :List(ChildText);
  flags @1 :List(Bool);
}

struct ChildData {
  value @0 :Int32;
}

struct DeepChild {
  id @0 :UInt16;
  tag @1 :Text;
}

struct DifficultNested {
  title @0 :Text;
  matrix @1 :List(List(Int16));
  nodes @2 :List(DeepChild);
  payload @3 :List(UInt8);
}

struct DifficultUnion {
  union {
    number @0 :Int32;
    label @1 :Text;
    child @2 :ChildData;
  }
  flags @3 :List(Bool);
  groups @4 :List(List(ChildData));
}
