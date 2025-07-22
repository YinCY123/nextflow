// operators are symbols that perform specific 
// functions on one or more values, and generally 
// make code easier to read.

assert 2 + 2 == 4
assert [2, 2] != 4
assert 'two plus two' != 'four'

// the assert keyword simply tests a condition and raises an error 
// if the condition is false. 

// all the above assert will successed.

assert 3 < 3.14
assert 3 <= 3
assert 'hello' < 'word' // strings are compared alphabetically

assert true && false == false
assert true || fase == true
assert !true == false

// in and !in operators can be used to test membership
assert 'lo wo' in 'Hello word!'
assert 2 in [1, 2, 3]

// arithmetic operators
assert 2 + 2 == 4
assert 2 - 2 == 0
assert 2 * 2 == 4
assert 2 ** 2 == 4 // exponent  
assert 2 % 2 == 0 // modulo 

assert [1, 2, 3] + [4] == [1, 2, 3, 4]