#!/bin/bash

rm -rf targets/src/*
rm -rf targets/ins/*

FUZZ_INS_DIR=$(realpath fuzzers/ins/)

USAGE="get_targets.sh <fuzz_name>"
FUZZ_NAME=$1

case $FUZZ_NAME in

    "afl")
        export CC_FUZZ=$(realpath ${FUZZ_INS_DIR}/afl-ins/bin/afl-clang-fast)
        ;;

    *)
        echo "Invalid fuzzer"
        echo $USAGE
        exit 1
        ;;

esac

echo "Using \"${CC_FUZZ}\"..."

for dir in targets/getters/*; do
    echo "Getting $(basename $dir)..."
    pushd $dir
        ./get.sh
    popd
done

