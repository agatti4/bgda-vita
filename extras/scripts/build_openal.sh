#!/bin/sh
# Rebuild OpenAL Soft 1.19.1 (the SDK's version) without the 16-byte
# alignment assumption that crashes the audio thread under GCC 15.
set -e
work=/tmp/openal-fix
rm -rf "$work" && mkdir -p "$work" && cd "$work"

curl -fsSL -o openal.tar.gz https://github.com/kcat/openal-soft/archive/refs/tags/openal-soft-1.19.1.tar.gz
curl -fsSL -o vita.patch https://raw.githubusercontent.com/isage/openal-soft/master/openal-soft-1.19.1-vita-1.patch
tar xzf openal.tar.gz
cd openal-soft-openal-soft-1.19.1
patch -p1 < ../vita.patch

sed -i 's/alignas(16) ALfloat v\[4\];/ALfloat v[4];/' OpenAL32/Include/alu.h
if grep -q 'alignas(16) ALfloat v\[4\];' OpenAL32/Include/alu.h; then
    echo "alignment fix did not apply" >&2
    exit 1
fi

cd build
cmake .. -DCMAKE_TOOLCHAIN_FILE="$VITASDK/share/vita.toolchain.cmake" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$VITASDK/arm-vita-eabi" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
    -DCMAKE_C_FLAGS="-std=gnu11 -Wno-error=implicit-function-declaration -Wno-error=int-conversion -Wno-error=incompatible-pointer-types"
make -j"$(nproc)"
make install
echo "Patched OpenAL installed."
