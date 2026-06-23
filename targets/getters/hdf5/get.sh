#!/bin/bash

if [[ -z $CC_FUZZ ]]; then
    echo "Fuzz compiler not set, exiting..."
    exit
fi

if [[ ! -f ${CC_FUZZ} ]]; then
    echo "Unable to find fuzz compiler \"${CC_FUZZ}\", exiting"
    exit
fi

INS_DIR=$(realpath ../../ins/hdf5-ins)
SRC_DIR=$(realpath ../../src/hdf5)

mkdir $INS_DIR

#use fuzz driver repo with disabled checksums/freelists for now
git clone https://github.com/Lurgypai/hdf5-drivers.git ${SRC_DIR}

pushd ${SRC_DIR}
    git checkout disable-checksum
    git status
    git rev-parse --short HEAD

    BINS="h5dump h5stat h5copy h5repack h5diff"

    mkdir build.afl.asan
    export AFL_USE_ASAN=1
    pushd build.afl.asan
        cmake \
          -DCMAKE_C_COMPILER=${CC_FUZZ} \
          -DCMAKE_C_FLAGS="-g -DNDEBUG" \
          -DCMAKE_CXX_FLAGS="-g -DNDEBUG" \
          -DCMAKE_INSTALL_PREFIX="${INS_DIR}/asan" \
          -DHDF5_ENABLE_ASSERTS=Off \
          ..
        make $BINS -j`nproc` && make install
        unset AFL_USE_ASAN
    popd

    # Note: MSAN doesn't currently work on MacOS (1/26/24, clang 17.0)
    mkdir build.afl.msan
    export AFL_USE_MSAN=1
    export AFL_MAP_SIZE=300000
    export AFL_USE_UBSAN=1
    pushd build.afl.msan
    cmake \
      -DCMAKE_C_COMPILER=${CC_FUZZ} \
      -DCMAKE_C_FLAGS="-g -DNDEBUG" \
      -DCMAKE_CXX_FLAGS="-g -DNDEBUG" \
      -DCMAKE_INSTALL_PREFIX="${INS_DIR}/msan" \
      -DHDF5_ENABLE_ASSERTS=Off \
      ..
    make $BINS -j`nproc` && make install
    unset AFL_USE_MSAN
    popd

    mkdir build.afl.cmplog
    export AFL_LLVM_CMPLOG=1
    pushd build.afl.cmplog
    cmake \
      -DCMAKE_C_COMPILER=${CC_FUZZ} \
      -DCMAKE_C_FLAGS="-g -DNDEBUG" \
      -DCMAKE_CXX_FLAGS="-g -DNDEBUG" \
      -DCMAKE_INSTALL_PREFIX="${INS_DIR}/cmplog" \
      -DHDF5_ENABLE_ASSERTS=Off \
      ..
    make $BINS -j`nproc` && make install
    unset AFL_LLVM_CMPLOG
    popd


    mkdir build.afl.raw
    pushd build.afl.raw
    cmake \
      -DCMAKE_C_COMPILER=${CC_FUZZ} \
      -DCMAKE_C_FLAGS="-g -DNDEBUG" \
      -DCMAKE_CXX_FLAGS="-g -DNDEBUG" \
      -DCMAKE_INSTALL_PREFIX="${INS_DIR}/raw" \
      -DHDF5_ENABLE_ASSERTS=Off \
      ..
    make $BINS -j`nproc` && make install
    popd

    mkdir build.gcc.cov
    pushd build.gcc.cov
    cmake \
      -DCMAKE_C_COMPILER=gcc \
      -DCMAKE_C_FLAGS="-g -fprofile-arcs -ftest-coverage -DNDEBUG" \
      -DCMAKE_CXX_FLAGS="-g -fprofile-arcs -ftest-coverage -DNDEBUG" \
      -DCMAKE_INSTALL_PREFIX="${INS_DIR}/cov" \
      -DHDF5_ENABLE_ASSERTS=Off \
      ..
    make $BINS -j`nproc` && make install
    popd

    mkdir build.gcc
    pushd build.gcc
    cmake \
      -DCMAKE_C_COMPILER=gcc \
      -DCMAKE_C_FLAGS="-g -DNDEBUG" \
      -DCMAKE_CXX_FLAGS="-g -DNDEBUG" \
      -DCMAKE_INSTALL_PREFIX="${INS_DIR}/gcc" \
      -DHDF5_ENABLE_ASSERTS=Off \
      ..
    make $BINS -j`nproc` && make install
popd

unzip -d ${INS_DIR}/models models.zip
