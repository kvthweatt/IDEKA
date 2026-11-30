#!/usr/bin/env bash
set -euo pipefail

idkc_cmd() {
    if [ -x ./idkc ]; then ./idkc "$@"; else idkc "$@"; fi
}

OUT=build/idkc/Linux/Release/idkc

echo "[1/5] Bootstrapping ... Compiler build 1 (seed compiler builds stage 1)"
idkc_cmd idkc.idk
cp -f "$OUT" ./idkc
cp -f "$OUT" ./idkc_stage1

echo "[2/5] Bootstrapping ... Compiler build 2 (stage 1 builds stage 2)"
idkc_cmd idkc.idk
cp -f "$OUT" ./idkc
cp -f "$OUT" ./idkc_stage2

echo "[3/5] Bootstrapping ... Compiler build 3 (stage 2 builds stage 3)"
idkc_cmd idkc.idk
cp -f "$OUT" ./idkc_stage3

echo "Verifying that stage 2 and stage 3 compilers are byte identical ..."
if ! cmp -s idkc_stage2 idkc_stage3; then
    echo "FAILED: stage 2 and stage 3 binaries differ."
    sha256sum idkc_stage2 idkc_stage3
    cmp -l idkc_stage2 idkc_stage3 | head -n 20 || true
    exit 1
fi
echo "OK: stage 2 and stage 3 are byte identical."
sha256sum idkc_stage3

echo "Copying IDEKA compiler executable to compiler root ..."
cp -f idkc_stage3 ./idkc
chmod +x ./idkc

echo "Copying IDEKA virtual machine executable to compiler root ..."
cp -f build/idkvm/Linux/Release/idkvm ./idkvm
chmod +x ./idkvm

echo "[4/5] Bootstrapping ... Stage 2 - Assembler"
idkc_cmd iasm_main.idk
echo "Copying IDEKA assembler executable to compiler root ..."
cp -f build/iasm/Linux/Release/iasm ./iasm
chmod +x ./iasm

echo "[5/5] Bootstrapping ... Stage 3 - Linker"
idkc_cmd ilink_main.idk
echo "Copying IDEKA linker executable to compiler root ..."
cp -f build/ilink/Linux/Release/ilink ./ilink
chmod +x ./ilink

echo "Bootstrap complete!"
echo 'Compile programs with `idkc program.idk`'
echo 'Run IVM ASM with `idkvm program.ivm`'
echo
echo "The IDEKA compiler binary is standalone, containing the IDKVM, assembler, and linker."
echo