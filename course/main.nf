#!/usr/bin/env nextflow

include { sayHello } from "./modules/sayHello.nf"
include { convertToUpper } from "./modules/convertToUpper.nf"
include { collectGreetings } from './modules/collectGreetings.nf'
include { cowpy } from "./modules/cowpy.nf"


params {
    greeting: Path = './data/greetings.csv'
    batch_name: String = "batch"
    character: String = "turkey"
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
        path 'hello_containers/intermediates'
        mode 'copy'
    }

    uppercased {
        path 'hello_containers/intermediates'
        mode 'copy'
    }

    collected {
        path 'hello_containers/intermediates'
        mode 'copy'
    }

    batch_report {
        path 'hello_containers'
        mode 'copy'
    }

    cowpy_art {
        path "hello_containers"
        mode 'copy'
    }
}
