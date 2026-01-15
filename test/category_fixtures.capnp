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

struct DifficultRoot {
  name @0 :Text;
  numbers @1 :List(UInt32);
  child @2 :ChildData;
  flags @3 :List(Bool);
}
