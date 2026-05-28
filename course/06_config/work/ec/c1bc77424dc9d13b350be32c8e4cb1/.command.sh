#!/bin/bash -ue
cat collected-yaml-output.txt | cowpy -c "stegosaurus" > cowpy-collected-yaml-output.txt
