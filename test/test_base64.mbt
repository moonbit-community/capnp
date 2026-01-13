///|
test "base64_decode_simple" {
  let encoded = "SGVsbG8gd29ybGQ=="
  let binary = base64_decode(encoded)
  inspect(binary)
}
