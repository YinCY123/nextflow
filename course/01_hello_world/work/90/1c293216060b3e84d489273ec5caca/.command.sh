#!/bin/bash -ue
cat UPPER-Hello-output.txt UPPER-Bonjour-output.txt UPPER-Hola-output.txt > "collected-trio-output.txt", emit: outfile
echo 'There are 3 greetings in this batch.' > 'trio-report.txt', emit: report
