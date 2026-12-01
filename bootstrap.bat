@echo off
setlocal

echo [1/5] Bootstrapping ... Compiler build 1 (seed compiler builds stage 1)
idkc idkc.idk --pedantic || goto :fail
copy build\idkc\Windows\Release\idkc.exe idkc.exe /Y >nul
copy build\idkc\Windows\Release\idkc.exe idkc_stage1.exe /Y >nul

echo [2/5] Bootstrapping ... Compiler build 2 (stage 1 builds stage 2)
idkc idkc.idk --pedantic || goto :fail
copy build\idkc\Windows\Release\idkc.exe idkc.exe /Y >nul
copy build\idkc\Windows\Release\idkc.exe idkc_stage2.exe /Y >nul

echo [3/5] Bootstrapping ... Compiler build 3 (stage 2 builds stage 3)
idkc idkc.idk --pedantic || goto :fail
copy build\idkc\Windows\Release\idkc.exe idkc_stage3.exe /Y >nul

echo Verifying that stage 2 and stage 3 compilers are byte identical ...
fc /b idkc_stage2.exe idkc_stage3.exe >nul
if errorlevel 1 (
    echo FAILED: stage 2 and stage 3 binaries differ.
    certutil -hashfile idkc_stage2.exe SHA256
    certutil -hashfile idkc_stage3.exe SHA256
    goto :fail
)
echo OK: stage 2 and stage 3 are byte identical.
certutil -hashfile idkc_stage3.exe SHA256

echo Copying IDEKA compiler executable to compiler root ...
copy idkc_stage3.exe idkc.exe /Y >nul

echo Copying IDEKA virtual machine executable to compiler root ...
copy build\idkvm\Windows\Release\idkvm.exe /Y

echo [4/5] Bootstrapping ... Stage 2 - Assembler
idkc iasm_main.idk --pedantic || goto :fail
echo Copying IDEKA assembler executable to compiler root ...
copy build\iasm\Windows\Release\iasm.exe /Y

echo [5/5] Bootstrapping ... Stage 3 - Linker
idkc ilink_main.idk --pedantic || goto :fail
echo Copying IDEKA linker executable to compiler root ...
copy build\ilink\Windows\Release\ilink.exe /Y

echo Bootstrap complete!
echo Compile programs with `idkc program.idk`
echo Run IVM ASM with `idkvm program.ivm`
echo.
echo The IDEKA compiler binary is standalone, containing the IDKVM, assembler, and linker.
echo.
exit /b 0

:fail
echo Bootstrap failed.
exit /b 1