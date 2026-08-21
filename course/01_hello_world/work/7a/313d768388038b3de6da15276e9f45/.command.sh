#!/bin/bash -ue
cat UPPER-Hola-output.txt UPPER-Hello-output.txt UPPER-Bonjour-output.txt > "collected-trio-output.txt"
echo 'There are 3 greetings in this batch.' > 'trio-report.txt'
