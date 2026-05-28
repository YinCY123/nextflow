#!/bin/bash -ue
cat UPPER-Hello-output.txt UPPER-Halo-output.txt UPPER-Banjour-output.txt > 'collected-trio-output.txt'
echo 'There were 3 greetings in this batch.' > 'trio-report.txt'
