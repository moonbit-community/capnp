# peter-jerry-ye/capnp

Low-level Cap'n Proto decoder/writer for MoonBit.

```mbt check
///|
test "build and decode" {
  let writer = MessageWriter::new()
  let root = MessageWriter::init_root_struct(writer, 1, 0)
  root.set_uint8(0, 42)
  let bytes = writer.to_bytes()
  let decoder = Decoder::from_bytes(bytes[:])
  let value = decoder.root().as_struct().read_uint8(0).to_int()
  inspect(value, content="42")
}
```
