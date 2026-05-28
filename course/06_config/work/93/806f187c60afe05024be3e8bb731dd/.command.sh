#!/bin/bash -ue
cat collected-conda-output.txt | cowpy -c "turkey" > cowpy-collected-conda-output.txt
