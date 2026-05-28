#!/bin/bash -ue
cat collected-batch-output.txt | cowpy -c "turtle" > cowpy-collected-batch-output.txt
