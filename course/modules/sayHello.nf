/*
use echo to print 'Hello World!' to a file
*/
process sayHello {
    input:
    val greeting

    output:
    path "${greeting}_output.txt"

    script:
    """
    echo "${greeting}" > "${greeting}_output.txt"
    """
}
