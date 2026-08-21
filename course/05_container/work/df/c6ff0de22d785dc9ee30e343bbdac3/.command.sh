#!/bin/bash -ue
cat collected-trio-output.txt | cowpy -c "cow" > cowpy-collected-trio-output.txt
