#!/bin/bash

rm -rf fuzzers/src/*
rm -rf fuzzers/ins/*

for dir in fuzzers/getters/*; do
    fuzzer_name=$(basename $dir)
    echo "Retrieving $fuzzer_name..."
    pushd $dir
        ./get.sh
    popd
done
