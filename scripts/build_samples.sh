#!/usr/bin/env bash
# Build the six inert samples S1-S6 inside the isolated VM.
# None of these files is malware. Do not run them: the method is static only.
set -e
cd ~/static_lab/samples
x86_64-w64-mingw32-gcc -O0 -o S3_benign_hello.exe ../src/hello_win.c
x86_64-w64-mingw32-gcc -O0 -o S4_sim_indicators.exe ../src/sim_win.c
gcc -O0 -o S5_sim_indicators.elf ../src/sim_linux.c
cp /usr/bin/ls S2_benign_ls.elf
upx -9 -o S6_sim_indicators_packed.exe S4_sim_indicators.exe
# Standard 68-byte EICAR antivirus test string (harmless by design)
echo -n 'X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*' > S1_eicar.com
ls -l
