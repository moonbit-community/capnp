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

## Status

- Unpacked message framing (segment table) + pointer decoding.
- Random-access arena: decode reads from `Bytes`/`IOReader` into memory, then traverses pointers.
- Writer builds a single in-memory segment and serializes via `to_bytes`/`write_to`.
- No schema codegen yet; current API is low-level struct/list access.

## Roadmap

- Schema-driven codegen that wraps the low-level decoder/writer.
- Multi-segment arena allocation + optional preallocation helpers.
- Packed encoding/decoding support.
- Random-access reader abstractions (mmap/ReaderAt) for large messages.
