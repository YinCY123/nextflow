// println 'he said "cheese" once.'
// println "he said 'cheese' once."

// There is an important difference between single-quoted and double-quoted 
// strings: Double-quoted strings support variable interpolations, while 
// single-quoted strings do not.

// def a = "world"
// print 'hello ' + a + "\n"

// def foxtype = "quick"
// def foxcolor = ['b', 'r', 'o', 'w', 'n']
// println "The $foxtype ${foxcolor.join()} fox"

// def x = "hello"
// println '$x + $y'


def text = """
    hello there James
    how are you today?
"""

// do not put any spaces after the backslash when using backslashes to contnue a 
// multi-line command. Spaces after the backslash will be interpreted as an escaped 
// space and will make your script incorrect.

def mylongCmdline = """
    blastp \
    -in $input_query \
    -out $output_file \
    -db $blast_database \
    -html
"""

def result = mylongCmdline.execute().text