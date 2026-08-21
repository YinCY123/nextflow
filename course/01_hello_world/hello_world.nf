/*
Each process describes what operation(s) the corresponding 
step in the pipeline should accomplish, while the workflow 
describes the dataflow logic that connects the various steps.

The process body must contain a script block which specifies 
the command to run, which can be anything you would be able 
to run in a command line terminal.

Importantly, the output definition does not determine what 
output will be created. It simply declares what is the 
expected output, so that Nextflow can look for it once 
execution is complete. This is necessary for verifying that 
the command was executed successfully and for passing the 
output to downstream processes if needed. Output produced 
that doesn't match what is declared in the output block will 
not be passed to downstream processes.
*/

process sayHello{
    // publishDir 'results/hello_world', mode: 'copy'. old way to customize output location
    input:
    val greeting

    output:
    path "${greeting}-output.txt"

    script:
    """
    echo 'hello, ${greeting}!' > "${greeting}-output.txt"
    """
}

process convertToUpper {
    input:
    path input_file

    output:
    path "UPPER-${input_file}"

    script:
    """
    cat "${input_file}" | tr '[a-z]' '[A-Z]' > "UPPER-${input_file}"
    """
}


process collectGreetings {
    input:
    path input_files
    val batch_name

    output:
    path "collected-${batch_name}-output.txt", emit: outfile
    path "${batch_name}-report.txt", emit: report

    script:
    count_greetings = input_files.size()
    """
    cat ${input_files} > "collected-${batch_name}-output.txt"
    echo 'There are ${count_greetings} greetings in this batch.' > '${batch_name}-report.txt'
    """
}

/*
setup pipeline default parameters

supported variable types: String, Integer, Float, Boolean, and Path 
*/

params{
    /*
    syntax: name: type = default_value
    */
    input: Path = "data/greeting.csv"
    batch: String = "batch"
}

workflow{
    main:
    greeting_ch = channel.fromPath(params.input)
                         .view{ v -> "before csv split: $v" }
                         .splitCsv()
                         .view{ v -> "after csv split: $v" }
                         .map{ row -> row[0] }
                         .view{ v -> "after extraction: $v" }

    sayHello(greeting_ch)
    convertToUpper(sayHello.out)
    collectGreetings(convertToUpper.out.collect(), params.batch)

    convertToUpper.out.view { v -> "before collection: $v" }
    convertToUpper.out.collect().view { v -> "after collection: $v" }

    publish:
    first_output = sayHello.out
    uppercased = convertToUpper.out
    collected = collectGreetings.out.outfile
    batch_report = collectGreetings.out.report
}

/*
output block sits _outside_ and _below_ the workflow block 
within the script.
*/

output{
    first_output{
        path "hello_workflow"
        mode "copy"
    }

    uppercased {
        path "hello_workflow"
        mode "copy"
    }

    collected {
        path "hello_workflow"
        mode "copy"
    }

    batch_report {
        path 'hello_workflow'
        mode 'copy'
    }
}
