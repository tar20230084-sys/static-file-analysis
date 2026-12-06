#!/usr/bin/env bash
# Install the tools used in the study (Kali Linux 2026.3) and create the lab folders.
set -e
sudo apt update
sudo apt install -y yara ghidra upx-ucl binutils file gcc mingw-w64 python3-pefile
mkdir -p ~/static_lab/{samples,hashes,strings,ghidra,yara,reports,src}
cp "$(dirname "$0")"/../src/*.c ~/static_lab/src/
cp "$(dirname "$0")"/../yara/lab_rules.yar ~/static_lab/yara/
# Tool versions (recorded in the paper, Table 4)
cat /etc/os-release | head -4; uname -r
file --version | head -1; sha256sum --version | head -1
strings --version | head -1; yara --version; upx --version | head -1
dpkg -l ghidra | tail -1
