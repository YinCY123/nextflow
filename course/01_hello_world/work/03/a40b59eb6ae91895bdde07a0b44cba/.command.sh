#!/bin/bash -ue
cat UPPER-Bonjour-output.txt UPPER-Hola-output.txt UPPER-Hello-output.txt > "collected-batch-output.txt", emit: ouutfile
echo 'There are 3 greetings in this batch.' > 'batch-report.txt', emit: report
