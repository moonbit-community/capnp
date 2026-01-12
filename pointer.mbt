///|
pub enum PointerKind {
  Struct
  List
  Far
  Capability
  Other
}

pub struct StructPointer {
  offset : Int
  data_words : UInt16
  ptr_words : UInt16
}

pub struct ListPointer {
  offset : Int
  element_size : ListElementKind
  size : UInt
}

pub struct FarPointer {
  offset : UInt
  segment_id : UInt
  two_word : Bool
}

pub struct CapabilityPointer {
  index : UInt
}

pub enum ListElementKind {
  Void
  Bit1
  Byte1
  Byte2
  Byte4
  Byte8
  Pointer
  Composite
}

pub enum ParsedPointer {
  Struct(StructPointer)
  List(ListPointer)
  Far(FarPointer)
  Capability(CapabilityPointer)
  Other
}

///|
pub fn parse_pointer(word : UInt) -> ParsedPointer {
  let kind = word & 0x3
  
  match kind {
    0 => {
      let offset_int = ((word >> 2) & 0x3fffffff).reinterpret_as_int()
      let offset = if (offset_int & 0x20000000) != 0 {
        offset_int | (-1 - 0x3fffffff)
      } else {
        offset_int
      }
      let data_words = ((word >> 32) & 0xffff).to_uint16()
      let ptr_words = ((word >> 48) & 0xffff).to_uint16()
      
      ParsedPointer::Struct(StructPointer::{ 
        offset: offset,
        data_words: data_words,
        ptr_words: ptr_words
      })
    }
    1 => {
      let offset_int = ((word >> 2) & 0x3fffffff).reinterpret_as_int()
      let offset = if (offset_int & 0x20000000) != 0 {
        offset_int | (-1 - 0x3fffffff)
      } else {
        offset_int
      }
      let element_size = (word >> 32) & 0x7
      let size = (word >> 35) & 0x1fffffff
      
      let kind = element_size_to_kind(element_size)
      ParsedPointer::List(ListPointer::{
        offset: offset,
        element_size: kind,
        size: size
      })
    }
    2 => {
      let two_word_uint = (word >> 2) & 0x1
      let two_word = two_word_uint != 0
      let offset = (word >> 3) & 0x1fffffff
      let segment_id = word >> 32
      
      ParsedPointer::Far(FarPointer::{
        offset: offset,
        segment_id: segment_id,
        two_word: two_word
      })
    }
    3 => {
      let kind = (word >> 2) & 0x3fffffff
      
      if kind == 0 {
        let index = word >> 32
        ParsedPointer::Capability(CapabilityPointer::{ index: index })
      } else {
        ParsedPointer::Other
      }
    }
    _ => ParsedPointer::Other
  }
}

pub fn element_size_to_kind(size : UInt) -> ListElementKind {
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

pub fn kind_to_element_size(kind : ListElementKind) -> UInt {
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

pub fn encode_struct_pointer(offset : Int, data_words : UInt16, ptr_words : UInt16) -> UInt {
  let offset_uint = offset.to_uint64() & 0x3fffffff
  let data_uint = data_words.to_uint64() & 0xffff
  let ptr_uint = ptr_words.to_uint64() & 0xffff
  
  let offset_part = offset_uint.to_uint()
  let data_part = (data_uint << 32).to_uint()
  let ptr_part = (ptr_uint << 48).to_uint()
  
  offset_part | data_part | ptr_part
}

pub fn encode_list_pointer(offset : Int, kind : ListElementKind, size : UInt) -> UInt {
  let offset_uint = offset.to_uint64() & 0x3fffffff
  
  let offset_part = offset_uint.to_uint()
  let size_word = size & 0x1fffffff
  let kind_word = kind_to_element_size(kind)
  
  let one : UInt = 1
  one | (offset_part << 2) | (kind_word << 32) | (size_word << 35)
}
