#!/bin/bash

for dir in fuzzers/*; do
    fuzzer_name=$(basename $dir)
    echo "Retrieving $fuzzer_name..."
    pushd $dir
        ./get.sh
    popd
done
