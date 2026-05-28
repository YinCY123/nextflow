/*
use echo to print 'Hello World!' to a file
*/



process sayHello{
    input:
    val greeting

    output:
    path "${greeting}_output.txt"

    script:
    """
    echo '${greeting}' > '${greeting}_output.txt'
    """
}


// pioeling parameters
params{
    input: Path = "data/greeting.csv"
    // String is the type of parameter - input
    // other variable types: Integer, Float, Boolen, Path
}


workflow {
    main:
    // create a channel for inputs
    greeting_ch = channel.fromPath(params.input)
                        .view { csv -> "before splitCSV: $csv" }
                        .splitCsv()
                        .view { csv -> "after splitCSV: $csv" }
                        .map { item -> item[0] }
                        .view {csv -> "After map: $csv"}

    // emit a greeting
    sayHello(greeting_ch)
    // the params.input instruct nextflow to expect a --input paramter from command line

    publish:
    first_output = sayHello.out
    // assign the output of the process to a variable
}

output {
    first_output{
        path 'channels'
        mode "copy"
    }
}