#!/bin/bash -ue
cat UPPER-Halo-output.txt UPPER-Hello-output.txt UPPER-Banjour-output.txt > 'collected-my_run-output.txt'
echo 'There were 3 greetings in this batch.' > 'my_run-report.txt'
