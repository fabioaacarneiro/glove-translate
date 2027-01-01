#!/bin/sh
# Builds glove-translate: the Bergamot translator (github.com/browsermt/bergamot-translator,
# the engine of the translations of Firefox) at a fixed commit, with the small server of
# glove-translate.cpp added to its programs. The result is build/app/glove-translate.
#
# x86-64-v2 (SSE4.2): it runs on any PC of the last 15 years; intgemm picks AVX2 or AVX-512
# while it runs. No BLAS: the sources of the WebAssembly build (as in Firefox), on the CPU.
set -eu
cd "$(dirname "$0")"
commit=9271618ebbdc5d21ac4dc4df9e72beb7ce644774
if [ ! -d src ]; then
    git clone -q https://github.com/browsermt/bergamot-translator.git src
fi
git -C src fetch -q --depth 1 origin "$commit" 2>/dev/null || true
git -C src checkout -q "$commit"
git -C src submodule update -q --init --recursive --depth 1
cp glove-translate.cpp src/app/
grep -q glove-translate src/app/CMakeLists.txt || cat >> src/app/CMakeLists.txt <<'CM'
add_executable(glove-translate glove-translate.cpp)
target_link_libraries(glove-translate PRIVATE bergamot-translator)
CM
mkdir -p build
cd build
cmake ../src -DCMAKE_BUILD_TYPE=Release -DUSE_WASM_COMPATIBLE_SOURCE=ON -DCOMPILE_WASM=OFF -DBUILD_ARCH=x86-64-v2 >/dev/null
make -j"$(nproc)" glove-translate >/dev/null
strip app/glove-translate
ls -l app/glove-translate
