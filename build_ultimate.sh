#!/bin/bash
# Ultimate Kernel A50 - build helper (Mint android-14.0 base)
set -e
cd "$(dirname "$0")"
[ -e toolchain ] || ln -sfn ~/toolchains/proton toolchain
export KBUILD_BUILD_USER=gord KBUILD_BUILD_HOST=UltimateKernel-A50
# Ultimate Touch: Samsung audio firmware (ABOX calliope + TFA9872 amp) is built into the kernel.
# Not in git (Samsung files): extract from your stock vendor with a50-oneui9-port/tools/ut_fw.sh -> ~/ut_fw
FW=${UT_FW:-~/ut_fw}
for f in calliope_sram.bin calliope_dram.bin calliope_iva.bin Tfa9872.cnt; do
  [ -s "$FW/$f" ] || { echo "E: missing $FW/$f - run: bash ~/a50-oneui9-port/tools/ut_fw.sh"; exit 1; }
  cp -f "$FW/$f" firmware/
done
# Ultimate Touch: Halium 11 / Ubuntu Touch on the stock Android 11 vendor (Mali for A11)
./build.sh -d a50 -v halium -a 11
