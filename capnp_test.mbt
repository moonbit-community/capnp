test "decode_primitives" {
  let data = @bytes.from_array([0x00, 0x00, 0x00, 0x01, 0x03, 0x00, 0x02, 0x00])
  
  let result = parse_message(data)
  
  match result {
    Ok(msg) => {
      let decoder = Decoder::new(msg)
      let root = Decoder::decode_root(decoder)
      
      match root {
        Ok(val) => {
          @json.inspect(val)
        }
        Err(e) => {
          inspect(CapnpError::to_string(e))
        }
      }
    }
    Err(e) => {
      inspect(CapnpError::to_string(e))
    }
  }
}
