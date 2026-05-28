#!/bin/bash -ue
cat UPPER-Hello_output.txt UPPER-Halo_output.txt UPPER-Banjour_output.txt > 'collected-trio-output.txt'
echo 'There were 3 greetings in this batch.' > 'trio-report.txt'
