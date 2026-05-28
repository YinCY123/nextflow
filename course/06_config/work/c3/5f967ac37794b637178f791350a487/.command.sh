#!/bin/bash -ue
cat UPPER-Banjour-output.txt UPPER-Hello-output.txt UPPER-Halo-output.txt > 'collected-rep3-output.txt'
echo 'There were 3 greetings in this batch.' > 'rep3-report.txt'
