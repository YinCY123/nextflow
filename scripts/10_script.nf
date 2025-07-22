def sayHello(){
    println 'Hello!'
}

def add(a, b){
    a + b
}

workflow {
    sayHello()
    println "2 + 2 = ${add(2,2)}"
}