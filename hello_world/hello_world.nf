/*
use echo to print 'Hello World!' to a file
*/


process sayHello{
    input:
    val greeting

    output:
    path 'output.txt'

    script:
    """
    echo '${greeting}' > output.txt
    """
}

// pioeling parameters
params{
    input: String = 'Hello mundo!'
    // String is the type of parameter - input
    // other variable types: Integer, Float, Boolen, Path
}

workflow {
    main:
    // emit a greeting
    sayHello(params.input)
    // the params.input instruct nextflow to expect a --input paramter from command line

    publish:
    first_output = sayHello.out
    // assign the output of the process to a variable
}

output {
    first_output{
        path 'hello_world'
        mode "copy"
    }
}