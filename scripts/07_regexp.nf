// use =~ to check whether a given pattern occurs anywhere in a string.


assert 'hello' =~ /hello/
assert 'hello word' =~ /hello/

// use ==~ to check whether a string matches a given regular expression 
// pattern exactly.

assert 'hello' ==~ /hello/
assert !('hello word' ==~ /hello/)