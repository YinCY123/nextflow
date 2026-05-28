#!/bin/bash -ue
cat UPPER-Hola-output.txt UPPER-Bonjour-output.txt UPPER-Hello-output.txt > 'collected-batch-output.txt'
echo 'There were 3 greetings in this batch.' > 'batch-report.txt'
