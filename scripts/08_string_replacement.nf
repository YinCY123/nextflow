def x = "colour".replaceFirst(/ou/, "o")

println x

def y = "cheesecheese".replaceAll(/cheese/, 'nice')
println y

// remove part of string
def z = 'Hello World!'.replaceFirst(/(?i)\s+Wo\w+/, '')
println z

//----------------

// capturing groups
def programVarsion = '2.7.3-beta'
def m = programVarsion =~ /(\d+)\.(\d+)\.(\d+)-?(.+)/

assert m[0] == ['2.7.3-beta', '2', '7', '3', 'beta']
assert m[0][1] == '2'
assert m[0][2] == '7'
assert m[0][3] == '3'
assert m[0][4] == 'beta'

//----------------

// def programVarsion = '2.7.3-beta'
// def (full, major, minor, patch, flavor) = (programVarsion =~ /(\d+)\.(\d+)\.(\d+)-?(.+)/)[0]

// println full
// println major
// println minor
// println patch
// println flavor