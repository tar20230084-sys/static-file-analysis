# Safe Static Analysis of Suspicious Files Using Hashing, String Extraction, Ghidra and YARA

Code and data for the course project by Tariq Fraihat, Khaled Yasar, Hani AlKarrian and Yaman
(Department of Information Technology, Princess Sumaya University for Technology, Amman, Jordan).

The project proposes a safe, repeatable **static** analysis model: files are examined inside an
isolated Kali Linux virtual machine and are **never executed**. Evidence is collected in four stages:

1. **Identity and integrity**: `file`, `sha256sum`
2. **Readable content**: `strings -a` and an indicator search with `grep`
3. **Program structure**: `objdump`, `readelf`, Shannon entropy, Ghidra decompilation
4. **Pattern matching**: four documented YARA rules, plus a false-positive test on benign binaries

## Safety notice

No real malware is used or included. The test samples are built from the C files in `src/`:
the "indicator" programs only **contain** suspicious-looking strings and never use them (they count
the strings and print a number). All URLs use the reserved `.invalid` domain, which can never resolve.
`S1` is the standard EICAR antivirus test string. Compiled samples are **not** stored in this
repository; rebuild them inside an isolated VM with the scripts below and do not run them.

## Repository structure

```
src/        C source of the test samples (hello_win.c, sim_win.c, sim_linux.c)
yara/       lab_rules.yar - the four YARA rules
scripts/    setup.sh, build_samples.sh, analyze.sh, fp_test.sh, entropy.py
results/    SHA-256 hashes and YARA results recorded during the experiment
```

## Environment

| Item | Version |
|---|---|
| Hypervisor | Oracle VirtualBox 7.2.22 on Windows 11 |
| Guest | Kali Linux 2026.3 (kernel 7.1.5), 4096 MB RAM, 2 vCPUs |
| Isolation | Network adapter "Not attached"; clipboard and drag-and-drop disabled; no shared folders; snapshot |
| Tools | file 5.47, sha256sum 9.10, binutils 2.47.50, YARA 4.6.0, Ghidra 12.2, UPX 4.2.4, gcc / mingw-w64 16.2 |

## How to reproduce

Inside the isolated Kali VM (network on only for the first step):

```bash
bash scripts/setup.sh          # install tools, create ~/static_lab, copy sources and rules
bash scripts/build_samples.sh  # build samples S1-S6 (then disconnect the network)
bash scripts/analyze.sh        # stages 1-4; outputs saved in ~/static_lab/reports
bash scripts/fp_test.sh        # YARA false-positive test on 500 benign binaries
```

Ghidra (stage 3): create a non-shared project, import each sample, run the default auto-analysis,
then record the number of functions, the defined strings (Search > For Strings) and the decompiled
`main` / `entry` function.

## Samples

| ID | File | Purpose |
|---|---|---|
| S1 | S1_eicar.com | EICAR antivirus test file |
| S2 | S2_benign_ls.elf | Benign Linux baseline (copy of /usr/bin/ls) |
| S3 | S3_benign_hello.exe | Benign Windows baseline |
| S4 | S4_sim_indicators.exe | Windows program with inert planted indicators |
| S5 | S5_sim_indicators.elf | Linux program with inert planted indicators |
| S6 | S6_sim_indicators_packed.exe | S4 packed with UPX (-9) |

## Main results

| ID | Strings | Indicator hits | Sections | Entropy (bits/byte) | Ghidra functions | YARA matches |
|---|---|---|---|---|---|---|
| S1 | 1 | 0 | - | 4.87 | - | EICAR_Test_File |
| S2 | 1,711 | 7 (benign URLs) | 30 | 6.05 | - | Generic_URL_Weak |
| S3 | 2,765 | 0 | 18 | 5.31 | - | none |
| S4 | 4,580 | 5 | 18 | 5.84 | 142 | SIM_Indicator_Strings, Generic_URL_Weak |
| S5 | 78 | 4 | 31 | 1.57 | 17 | SIM_Indicator_Strings, Generic_URL_Weak |
| S6 | 2,340 | 2 (fragments) | 3 (UPX0-2) | 6.95 | 4 | UPX_Packed_PE only |

False-positive test on 500 benign Kali binaries: `Generic_URL_Weak` matched 147 (29.4%); the other
three rules matched 0. Packing (S6) hid the planted indicators from the strings search and from
`SIM_Indicator_Strings`, but the packer rule, the section layout, the higher entropy and the very low
function and string counts revealed the concealment.

Full hashes: `results/sha256_baseline.txt`. Full YARA output: `results/yara_results.txt`.
