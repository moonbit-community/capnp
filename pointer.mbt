///|
#derive(ToJson, Eq, Debug)
pub(all) enum ListElementKind {
  Void
  Bit1
  Byte1
  Byte2
  Byte4
  Byte8
  Pointer
  Composite
}

///|
priv struct StructPointer {
  offset_words : Int32
  data_words : UInt16
  ptr_words : UInt16
}

///|
priv struct ListPointer {
  offset_words : Int32
  element_kind : ListElementKind
  size : UInt32
}

///|
priv struct FarPointer {
  offset_words : UInt32
  segment_id : UInt32
  two_word : Bool
}

///|
priv struct CapabilityPointer {
  index : UInt32
}

///|
priv enum PointerWord {
  Struct(StructPointer)
  List(ListPointer)
  Far(FarPointer)
  Capability(CapabilityPointer)
  Other
}

///|
fn parse_pointer(word : UInt64) -> PointerWord {
  let kind = (word & 0x3).to_uint()
  match kind {
    0 => {
      let offset_bits = ((word >> 2) & 0x3fffffff).to_uint()
      let offset_int = offset_bits.reinterpret_as_int()
      let offset = if (offset_int & 0x20000000) != 0 {
        offset_int | (-1 - 0x3fffffff)
      } else {
        offset_int
      }
      let data_words = ((word >> 32) & 0xffff).to_uint16()
      let ptr_words = ((word >> 48) & 0xffff).to_uint16()
      PointerWord::Struct(StructPointer::{
        offset_words: offset,
        data_words,
        ptr_words,
      })
    }
    1 => {
      let offset_bits = ((word >> 2) & 0x3fffffff).to_uint()
      let offset_int = offset_bits.reinterpret_as_int()
      let offset = if (offset_int & 0x20000000) != 0 {
        offset_int | (-1 - 0x3fffffff)
      } else {
        offset_int
      }
      let element_size = ((word >> 32) & 0x7).to_uint()
      let size = ((word >> 35) & 0x1fffffff).to_uint()
      let kind = element_size_to_kind(element_size)
      PointerWord::List(ListPointer::{
        offset_words: offset,
        element_kind: kind,
        size,
      })
    }
    2 => {
      let two_word_uint = ((word >> 2) & 0x1).to_uint()
      let two_word = two_word_uint != 0
      let offset = ((word >> 3) & 0x1fffffff).to_uint()
      let segment_id = (word >> 32).to_uint()
      PointerWord::Far(FarPointer::{
        offset_words: offset,
        segment_id,
        two_word,
      })
    }
    3 => {
      let other_kind = ((word >> 2) & 0x3fffffff).to_uint()
      if other_kind == 0 {
        let index = (word >> 32).to_uint()
        PointerWord::Capability(CapabilityPointer::{ index, })
      } else {
        PointerWord::Other
      }
    }
    _ => PointerWord::Other
  }
}

///|
fn element_size_to_kind(size : UInt32) -> ListElementKind {
  if size == 0 {
    ListElementKind::Void
  } else if size == 1 {
    ListElementKind::Bit1
  } else if size == 2 {
    ListElementKind::Byte1
  } else if size == 3 {
    ListElementKind::Byte2
  } else if size == 4 {
    ListElementKind::Byte4
  } else if size == 5 {
    ListElementKind::Byte8
  } else if size == 6 {
    ListElementKind::Pointer
  } else {
    ListElementKind::Composite
  }
}

///|
fn kind_to_element_size(kind : ListElementKind) -> UInt32 {
  match kind {
    ListElementKind::Void => 0
    ListElementKind::Bit1 => 1
    ListElementKind::Byte1 => 2
    ListElementKind::Byte2 => 3
    ListElementKind::Byte4 => 4
    ListElementKind::Byte8 => 5
    ListElementKind::Pointer => 6
    ListElementKind::Composite => 7
  }
}

///|
fn encode_struct_pointer(
  offset_words : Int32,
  data_words : UInt16,
  ptr_words : UInt16,
) -> UInt64 {
  // A zero word means null. Point an empty struct at the pointer itself.
  let offset = if data_words == 0 && ptr_words == 0 { -1 } else { offset_words }
  encode_struct_word(offset, data_words, ptr_words)
}

///|
fn encode_struct_word(
  offset_or_count : Int32,
  data_words : UInt16,
  ptr_words : UInt16,
) -> UInt64 {
  let offset_uint = offset_or_count.to_uint64() & 0x3fffffff
  let data_uint = data_words.to_uint64() & 0xffff
  let ptr_uint = ptr_words.to_uint64() & 0xffff
  let offset_part = offset_uint << 2
  let data_part = data_uint << 32
  let ptr_part = ptr_uint << 48
  offset_part | data_part | ptr_part
}

///|
fn encode_list_pointer(
  offset_words : Int32,
  kind : ListElementKind,
  size : UInt32,
) -> UInt64 {
  let offset_uint = offset_words.to_uint64() & 0x3fffffff
  let offset_part = offset_uint << 2
  let size_word = (size & 0x1fffffff).to_uint64()
  let kind_word = kind_to_element_size(kind).to_uint64()
  let one : UInt64 = 1
  one | offset_part | (kind_word << 32) | (size_word << 35)
}

///|
