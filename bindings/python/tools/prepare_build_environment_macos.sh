#!/bin/bash
set -e
set -x

ROOT_DIR="$PWD"
ICU_ROOT="$ROOT_DIR/icu"

# Download and compile ICU from sources (same version as Linux), so that it
# matches the target architecture and MACOSX_DEPLOYMENT_TARGET.
ICU_VERSION=${ICU_VERSION:-73.2}
curl --fail --retry 3 -L -O https://github.com/unicode-org/icu/releases/download/release-${ICU_VERSION/./-}/icu4c-${ICU_VERSION/./_}-src.tgz
tar xf icu4c-*-src.tgz
cd icu/source
CFLAGS="-O3 -fPIC" CXXFLAGS="-O3 -fPIC" ./configure --disable-shared --enable-static --prefix="$ICU_ROOT"
make -j3 install
cd "$ROOT_DIR"

# Install cmake if missing.
command -v cmake || pip install cmake

# Build Tokenizer.
rm -rf build
mkdir build
cd build
cmake -DLIB_ONLY=ON -DICU_ROOT="$ICU_ROOT" -DCMAKE_INSTALL_PREFIX="$ROOT_DIR/build/install" ..
VERBOSE=1 make -j3 install
cd "$ROOT_DIR"
