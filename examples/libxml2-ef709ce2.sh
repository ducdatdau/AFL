#!/bin/bash

set -euo pipefail

git clone https://gitlab.gnome.org/GNOME/libxml2.git libxml2_ef709ce2
cd libxml2_ef709ce2; git checkout ef709ce2

mkdir obj-afl

export SUBJECT=$PWD 
export AFL=$HOME/AFL
export CC=$AFL/afl-clang-fast
export CXX=$AFL/afl-clang-fast++
export LDFLAGS="-lpthread"

./autogen.sh
make distclean

cd obj-afl
CFLAGS="-g -O2" CXXFLAGS="-g -O2" ../configure --disable-shared --prefix="$(pwd)"
make clean; make -j4

sudo sh -c 'echo core > /proc/sys/kernel/core_pattern'

mkdir in
# copy aflgo-seed from AFLGo
cp $SUBJECT/../aflgo-seed/* in

$AFL/afl-fuzz -m none -i in -o out ./xmllint --valid --recover @@