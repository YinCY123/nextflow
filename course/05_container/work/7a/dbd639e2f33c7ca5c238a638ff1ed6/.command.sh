#!/bin/bash -ue
cat collected-trio-output.txt | cowpy -c "mice" > cowpy-collected-trio-output.txt
