#!/bin/bash
# Ultimate Kernel A50 - build helper (Mint android-14.0 base)
set -e
cd "$(dirname "$0")"
[ -e toolchain ] || ln -sfn ~/toolchains/proton toolchain
export KBUILD_BUILD_USER=gord KBUILD_BUILD_HOST=UltimateKernel-A50
# Ultimate Touch: Samsung audio firmware is built into the kernel - ABOX loads it at probe, before
# rootfs/vendor exist: calliope DSP + TFA9872 amp (required) and the voice-processing parameters
# AP_AUDIO_SLSI / APBargeIn / APBiBF (+ tfadsp if the vendor has it). Without the SLSI params
# call audio (VSS) runs unconfigured and crackles.
# Not in git (Samsung files): extract from your stock vendor with a50-oneui9-port/tools/ut_fw.sh -> ~/ut_fw
FW=${UT_FW:-~/ut_fw}
LIST=""
for f in calliope_sram.bin calliope_dram.bin calliope_iva.bin Tfa9872.cnt AP_AUDIO_SLSI.bin APBargeIn_AUDIO_SLSI.bin APBiBF_AUDIO_SLSI.bin tfadsp.bin; do
  if [ -s "$FW/$f" ]; then cp -f "$FW/$f" firmware/; LIST="$LIST $f"
  elif [ "$f" != tfadsp.bin ]; then echo "E: missing $FW/$f - run: bash ~/a50-oneui9-port/tools/ut_fw.sh"; exit 1; fi
done
sed -i "s|^CONFIG_EXTRA_FIRMWARE=.*|CONFIG_EXTRA_FIRMWARE=\"${LIST# }\"|" kernel/configs/mint_variant_halium.config
echo "built-in firmware:$LIST"
# Ultimate Touch: Halium 11 / Ubuntu Touch on the stock Android 11 vendor (Mali for A11)
./build.sh -d a50 -v halium -a 11
