#!/bin/bash -ue
cat UPPER-Banjour-output.txt UPPER-Hello-output.txt UPPER-Halo-output.txt > 'collected-output_mode-output.txt'
echo 'There were 3 greetings in this batch.' > 'output_mode-report.txt'
