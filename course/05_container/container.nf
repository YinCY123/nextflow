// include modules
include { sayHello } from './modules/sayHello.nf'
include { convertToUpper } from './modules/convertToUpper.nf'
include { collectGreetings } from './modules/collectGreetings.nf'
include { cowpy } from './modules/cowpy.nf'

// pipeline parameters
params{
    input: Path = "data/greeting.csv"
    // Path is the type of parameter - input
    // variable types: Integer, Float, Boolen, Path, String

    batch: String = 'trio'
    character: String = "turtle"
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
    cowpy(collectGreetings.out.outfile, params.character)


    publish:
    first_output = sayHello.out
    uppercased = convertToUpper.out
    collected = collectGreetings.out.outfile
    batch_report = collectGreetings.out.report
    cowpy_out = cowpy.out
}

output {
    first_output{
        path 'container'
        mode "copy"
    }

    cowpy_out {
        path "container"
        mode "copy"
    }

    uppercased{
        path "container"
        mode 'copy'
    }

    collected {
        path 'container'
        mode 'copy'
    }

    batch_report {
        path 'container'
        mode 'copy'
    }
}
