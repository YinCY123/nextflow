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

process convertToUpper {
    input:
    path input_file

    output:
    path "UPPER-${input_file}"

    script:
    """
    cat '${input_file}' | tr '[a-z]' '[A-Z]' > 'UPPER-${input_file}'
    """
}

process collectGreetings {
    input: // the parameter of collectedGreetings
    path input_files
    val batch_name

    output:
    path "collected-${batch_name}-output.txt", emit: outfile
    path "${batch_name}-report.txt", emit: report

    script:
    count_greetings = input_files.size()
    """
    cat ${input_files} > 'collected-${batch_name}-output.txt'
    echo 'There were ${count_greetings} greetings in this batch.' > '${batch_name}-report.txt'
    """
}

// pioeling parameters
params{
    input: Path = "data/greeting.csv"
    // Path is the type of parameter - input
    // variable types: Integer, Float, Boolen, Path, String

    batch: String = 'batch'
}

workflow {
    main:
    // create a channel for inputs
    greeting_ch = channel.fromPath(params.input)
                        .view { csv -> "before splitCSV: $csv" }
                        .splitCsv()
                        .map { item -> item[0] }
                        .view {csv -> "afetr splitCSV: $csv"}

    // emit a greeting
    sayHello(greeting_ch)
    // the params.input instruct nextflow to expect a --input paramter from command line

    // Conveniently, Nextflow automatically packages the output of a process into a channel.
    // We can refer to the output channel of a process as <process>.out

    convertToUpper(sayHello.out)
    collectGreetings(convertToUpper.out.collect(),params.batch)

    publish:
    first_output = sayHello.out
    uppercased = convertToUpper.out
    collected = collectGreetings.out.outfile
    batch_report = collectGreetings.out.report
}

output {
    first_output{
        path 'workflow'
        mode "copy"
    }

    uppercased{
        path "workflow"
        mode 'copy'
    }

    collected {
        path 'workflow'
        mode 'copy'
    }

    batch_report {
        path 'collectGreetings.out.report'
        mode 'copy'
    }
}
