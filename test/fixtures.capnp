@0xc0b52d4d4d3f8c6d;

struct Root {
  texts @0 :List(Text);
  ints @1 :List(Int32);
  flags @2 :List(Bool);
  u16s @3 :List(UInt16);
  child @4 :Child;
  children @5 :List(Child);
}

struct Child {
  value @0 :UInt32;
  name @1 :Text;
}
