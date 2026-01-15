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

## Tests and fixtures

- Test fixtures are generated with `capnp convert` and committed as MoonBit byte literals.
- Generated fixtures are top-level `let ... : Bytes = ...` bindings (no helper functions).
- Categories:
  - Simple: single-field primitives (`test/simple_test.mbt`).
  - Medium: ordered structs + lists (`test/medium_test.mbt`).
  - Difficult: nested lists/structs/unions (`test/difficult_test.mbt`).
- Regenerate fixtures (requires `capnp` in PATH):

```sh
python3 scripts/gen_convert_fixtures.py
python3 scripts/gen_category_fixtures.py
```

- Schemas live in `test/fixtures.capnp` and `test/category_fixtures.capnp`.
- New cases should be added as text-format inputs in `scripts/gen_category_fixtures.py`; no manual byte crafting.
- Run tests with `moon test`.

## Roadmap

- Schema-driven codegen that wraps the low-level decoder/writer.
- Multi-segment arena allocation + optional preallocation helpers.
- Packed encoding/decoding support.
- Random-access reader abstractions (mmap/ReaderAt) for large messages.
