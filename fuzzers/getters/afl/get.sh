#!/bin/bash

INS_DIR=$(realpath ../../ins/afl-ins)
SRC_DIR=$(realpath ../../src)

if [[ -e ${SRC_DIR} ]]; then
    echo "Source directory \"${SRC_DIR}\" exists, removing..."
    rm -rf ${SRC_DIR}
fi

git clone https://github.com/AFLplusplus/AFLplusplus.git ${SRC_DIR}

pushd ${SRC_DIR}
    make -j`nproc`
    PREFIX=${INS_DIR} make install
popd
