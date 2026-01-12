///|
test "fib" {
  let array = [1, 2, 3, 4, 5].map((x) => x)

  // `inspect` is used to check the output of the function
  // Just write `inspect(value)` and execute `moon test --update`
  // to update the expected output, and verify them afterwards
  inspect(array, content="[1, 2, 3, 4, 5]")
}

///|
test "sum" {
  let array = [1, 2, 3, 4, 5]
  inspect(array.fold(init=0, (a, b) => a + b), content="15")
}