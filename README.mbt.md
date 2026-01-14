# peter-jerry-ye/capnp

Low-level Cap'n Proto reader/builder for MoonBit.

```mbt check
///|
test "build and decode" {
  let builder = MessageBuilder::new()
  let root = MessageBuilder::init_root_struct(builder, 1, 0)
  root.set_uint8(0, 42)
  let bytes = builder.to_bytes()
  let reader = Reader::from_bytes(bytes[:])
  let value = reader.root().as_struct().read_uint8(0).to_int()
  inspect(value, content="42")
}
```
