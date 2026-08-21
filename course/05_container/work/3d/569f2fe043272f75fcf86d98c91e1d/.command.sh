#!/bin/bash -ue
cat collected-trio-output.txt | cowpy -c "tux" > cowpy-collected-trio-output.txt
