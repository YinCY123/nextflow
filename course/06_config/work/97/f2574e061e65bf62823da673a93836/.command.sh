#!/bin/bash -ue
cat UPPER-Banjour-output.txt UPPER-Halo-output.txt UPPER-Hello-output.txt > 'collected-conda-output.txt'
echo 'There were 3 greetings in this batch.' > 'conda-report.txt'
