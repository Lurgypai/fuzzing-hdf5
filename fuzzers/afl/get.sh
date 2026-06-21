#!/bin/bash

git clone https://github.com/AFLplusplus/AFLplusplus.git
pushd AFLplusplus
    make -j`nproc`
popd
