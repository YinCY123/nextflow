#!/bin/bash -ue
cat UPPER-Halo-output.txt UPPER-Hello-output.txt UPPER-Banjour-output.txt > 'collected-conda-output.txt'
echo 'There were 3 greetings in this batch.' > 'conda-report.txt'
