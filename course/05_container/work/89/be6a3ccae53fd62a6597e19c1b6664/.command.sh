#!/bin/bash -ue
cat collected-trio-output.txt | cowpy -c "kitty" > cowpy-collected-trio-output.txt
