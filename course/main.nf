#!/usr/bin/env nextflow

include { sayHello } from "./modules/sayHello.nf"
include { convertToUpper } from "./modules/convertToUpper.nf"
include { collectGreetings } from './modules/collectGreetings.nf'
include { cowpy } from "./modules/cowpy.nf"

// moved to the nextflow.config file
params {
    greeting: Path
    batch_name: String
    character: String
}

workflow {
    main:
    // greeting_array = ['Hello', 'Bnjour', 'Hola']

    // read from file
    greeting_ch = channel.fromPath(params.greeting)
                         .splitCsv()
                         .map{ item -> item[0]}

    sayHello(greeting_ch)
    convertToUpper(sayHello.out)
    collectGreetings(convertToUpper.out.collect(), params.batch_name)
    cowpy(collectGreetings.out.outfile, params.character)

    publish:
    first_output = sayHello.out
    uppercased = convertToUpper.out
    collected = collectGreetings.out.outfile
    batch_report = collectGreetings.out.report
    cowpy_art = cowpy.out
}

output {
    first_output {
        path "${params.batch_name}/intermediates/sayHello"
        mode 'copy'
    }

    uppercased {
        path "${params.batch_name}/intermediates/convertToUpper"
        mode 'copy'
    }

    collected {
        path "${params.batch_name}/intermediates/collectGreetings"
        mode 'copy'
    }

    batch_report {
        path "${params.batch_name}/intermediates/collectGreetings"
        mode 'copy'
    }

    cowpy_art {
        path "${params.batch_name}/intermediates/cowpy"
        mode 'copy'
    }
}
