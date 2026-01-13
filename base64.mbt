///|
/// Base64 decoding utilities for Cap'n Proto test data
/// Based on RFC 4648

///|
pub fn base64_decode(input : String) -> Bytes {
  let alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  let len_int = input.length()
  let buffer : Array[Byte] = []
  let mut i = 0
  while i < len_int {
    let c = input[i]
    if c == ' ' || c == '\n' || c == '\r' || c == '\t' {
      i = i + 1
      continue
    }
    let c1 = decode_char(c, alphabet)
    i = i + 1
    let c2 : Int = if i < len_int {
      let c = input[i]
      if c == '=' {
        64
      } else {
        decode_char(c, alphabet)
      }
    } else {
      64
    }
    i = i + 1
    let c3 : Int = if i < len_int {
      let c = input[i]
      if c == '=' {
        64
      } else {
        decode_char(c, alphabet)
      }
    } else {
      64
    }
    i = i + 1
    let c4 : Int = if i < len_int {
      let c = input[i]
      if c == '=' {
        64
      } else {
        decode_char(c, alphabet)
      }
    } else {
      64
    }
    i = i + 1
    let combined = (c1 << 18) | (c2 << 12) | (c3 << 6) | c4
    buffer.push(((combined >> 16) & 0xff).to_byte())
    if c3 < 64 {
      buffer.push(((combined >> 8) & 0xff).to_byte())
    }
    if c4 < 64 {
      buffer.push((combined & 0xff).to_byte())
    }
  }
  Bytes::from_array(buffer)
}

///|
fn decode_char(c : UInt16, alphabet : String) -> Int {
  if c == 61 {
    64
  } else {
    find_char_in_alphabet(c, alphabet)
  }
}

///|
fn find_char_in_alphabet(c : UInt16, alphabet : String) -> Int {
  let len_uint = alphabet.length()
  let mut i_uint : UInt16 = 0
  while i_uint < len_uint {
    if alphabet[i_uint] == c {
      return i_uint.to_int()
    }
    i_uint = i_uint + 1
  }
  0
}
