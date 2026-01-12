# Cap'n Proto Encoder/Decoder Implementation Plan

## Overview
Implement a full Cap'n Proto binary encoder/decoder for MoonBit supporting primitive types, structs, lists, blobs, enums, unions, and inter-segment pointers.

## API Design

### Core Types

```moonbit
// Core types representing decoded Cap'n Proto values
type CapValue 
  = Void
  | Bool(Bool)
  | Int8(Int8) | Int16(Int16) | Int32(Int) | Int64(Int64)
  | UInt8(Byte) | UInt16(UInt16) | UInt32(UInt) | UInt64(UInt64)
  | Float32(Float) | Float64(Double)
  | Text(String)
  | Data(Bytes)
  | Enum(UInt16)
  | Struct(CapStruct)
  | List(CapList)

struct CapStruct {
  data : BytesView          // Data section (xor'd with defaults)
  pointers : ArrayView[CapValue]  // Pointer section
}

struct CapList {
  element_type : ListElementKind
  values : Array[CapValue]
}

enum ListElementKind 
  = Void | Bit1 | Byte1 | Byte2 | Byte4 | Byte8 | Pointer | Composite

// Encoder/Decoder types
type Encoder
type Decoder

struct CapnpError {
  message : String
  location : String?
}
```

### Main API Functions

```moonbit
// Decoder API
pub fn Decoder::new(data : BytesView) -> Decoder
pub fn Decoder::decode_root(self : Decoder) -> Result[CapValue, CapnpError]
pub fn Decoder::get_struct_field(self : Decoder, struct : CapStruct, offset : Int, size : Int) -> Result[CapValue, CapnpError]
pub fn Decoder::get_pointer(self : Decoder, struct : CapStruct, offset : Int) -> Result[CapValue, CapnpError]

// Encoder API  
pub fn Encoder::new() -> Encoder
pub fn Encoder::encode_root(self : Encoder, value : CapValue) -> Bytes
pub fn Encoder::add_segment(self : Encoder) -> Unit
```

## Implementation Architecture

### File Organization

```
capnp/
├── errors.mbt              # Error types and handling
├── pointer.mbt            # Pointer encoding/decoding (64-bit words)
├── primitives.mbt         # Primitive type encoding/decoding
├── struct.mbt            # Struct handling
├── list.mbt              # List handling (including struct lists)
├── blob.mbt              # Data/Text blob handling
├── segment.mbt           # Segment management and framing
├── decoder.mbt           # Main decoder logic
├── encoder.mbt           # Main encoder logic
├── packing.mbt           # Optional: Packing compression (future)
└── capnp.mbt             # Public API exports
```

### Key Implementation Details

#### 1. Pointer Encoding (pointer.mbt)
Parse 64-bit pointer words:
- Struct pointer: `[00, offset(30), data_size(16), ptr_size(16)]`
- List pointer: `[01, offset(30), element_size(3), list_size(29)]`
- Far pointer: `[10, ..., segment_id(32), offset(29)]`
- Capability pointer: `[11, 0(30), index(32)]`

#### 2. Primitive Encoding (primitives.mbt)
- Little-endian encoding for integers/floats
- Bit-level packing for Booleans (8 bits per byte)
- XOR with default values for struct data fields

#### 3. Struct Handling (struct.mbt)
- Data section offset from pointer end
- Pointer section immediately follows data section
- Field access using compiled schema offsets

#### 4. List Handling (list.mbt)
- Element sizes: 0 (void), 1 (bit), 1/2/4/8 bytes, pointer, composite
- Struct lists: tag word + element data
- Bit-packed bool lists

#### 5. Segment Management (segment.mbt)
- Message framing: `[segment_count-1, segment_sizes... padding, segments...]`
- Inter-segment pointer resolution
- Traversal limit for DoS protection

#### 6. Blob Handling (blob.mbt)
- Text: UTF-8 validation + NUL terminator
- Data: raw byte blob

## Test Schema Design

Create comprehensive test schemas using `capnp convert`:

```
test/schemas/
├── primitives.capnp       # All primitive types
├── structs.capnp         # Nested structs with various field types
├── lists.capnp           # Lists of various types including struct lists
├── blobs.capnp           # Text and Data blobs
├── enums.capnp           # Enum fields
├── unions.capnp          # Union fields
├── multi_segment.capnp   # Multi-segment messages
└── complex.capnp         # Combined features
```

### Example Test Schema

```capnp
@0xdb809846b722189b;
struct SimpleStruct {
  boolField @0 : Bool;
  int8Field @1 : Int8;
  int16Field @2 : Int16;
  int32Field @3 : Int32;
  int64Field @4 : Int64;
  floatField @5 : Float32;
  doubleField @6 : Float64;
  textField @7 : Text;
  dataField @8 : Data;
}
```

### Test Workflow

1. Create `.capnp` schema
2. Generate JSON test data
3. Use `capnp convert json:binary schema.capnp Type < test.json > test.bin`
4. Use `capnp convert binary:json schema.capnp Type < test.bin > verify.json`
5. Implement decoder/encoder and verify round-trip

## Implementation Phases

### Phase 1: Foundation (errors, pointer parsing)
- Error types
- Pointer word parsing logic
- Test infrastructure setup

### Phase 2: Primitives + Basic Structs
- Primitive type encoding/decoding
- Simple struct (data section only)
- Message framing

### Phase 3: Pointers + Blobs
- Pointer section handling
- Text and Data blobs

### Phase 4: Lists
- Primitive lists
- Pointer lists
- Struct lists (composite)

### Phase 5: Advanced Features
- Inter-segment pointers
- Multi-segment messages
- Enum handling
- Union support

### Phase 6: Comprehensive Testing
- Full round-trip encoding/decoding
- Golden tests using `capnp convert`
- Edge cases and error handling

## Dependencies

Standard library packages already available:
- `@buffer` - Buffer for encoding
- `@bytes` - Bytes/BytesView for decoding
- `@encoding/utf8` - UTF-8 validation for Text
- `@byte`, `@int`, `@uint`, `@int64`, `@uint64`, `@float`, `@double` - Primitive types
- `@json` - For JSON test data

## Testing Strategy

1. **Golden tests**: Use `capnp convert` to generate binary from JSON, verify round-trip
2. **Unit tests**: Test individual components (pointer parsing, primitive encoding)
3. **Integration tests**: Full message encoding/decoding
4. **Edge cases**: Null pointers, zero-sized structs, malformed input
