// a closure is a function that can be used like a regular value.
// Typically, closures are passed as arguments to higher-order functions
// to express computations in a declarative manner.

// def square = {v -> v * v}
// println square(9)

// def y = [1, 2, 3, 4].collect(square)
// println y

//-------------
// def y = ["yue": "wu", "mark": "williams", "Sudha": "Kumari"].each{key, value -> println "$key = $value"}
// println y

//closure can access variables outside of their scope
// def counts = ["China": 1, "India": 2, "USA": 3]
// def result = 0
// counts.keySet().each {v -> result += counts[v]}
// println result

def counts = ["China": 1, "India": 2, "USA": 3]
def result = counts.values().inject {sum, v -> sum + v}
println result