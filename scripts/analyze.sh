#!/usr/bin/env bash
# Run the four stages of the static analysis model on all samples.
# Outputs are saved in ~/static_lab/reports, ~/static_lab/strings and ~/static_lab/hashes.
cd ~/static_lab/samples
R=../reports
SCRIPTS="$(dirname "$(readlink -f "$0")")"

# Stage 1: identity and integrity
{ date; ls -l; file *; sha256sum *; } | tee $R/stage1_identity.txt
sha256sum * > ../hashes/sha256_baseline.txt

# Stage 2: readable content
for f in *; do strings -a "$f" > ../strings/$f.txt; done
{
  wc -l ../strings/*.txt
  grep -ciE "http|\.invalid|cmd\.exe|wget|/bin/sh|cron|CurrentVersion|Mozilla|MARKER" ../strings/*.txt
  grep -iE "http|\.invalid|cmd\.exe|wget|/bin/sh|cron|CurrentVersion|Mozilla|MARKER" ../strings/S4*.txt ../strings/S5*.txt ../strings/S6*.txt
  grep -E "UPX|EICAR" ../strings/*.txt
  grep -iE "http|cron|/bin/sh|wget" ../strings/S2*.txt
} | tee $R/stage2_strings.txt

# Stage 3: program structure and entropy (Ghidra analysis is done in the GUI)
{
  for f in S3* S4* S6*; do echo "== $f"; objdump -h $f | grep -E "^ +[0-9]" | awk '{print $2, $3}'; done
  for f in S3* S4* S6*; do echo "== $f"; objdump -p $f | grep "DLL Name"; done
  for f in S2* S5*; do echo "== $f"; readelf -h $f | grep -E "Type|Machine|Number of section"; readelf -d $f | grep NEEDED; done
  python3 "$SCRIPTS/entropy.py" *
} | tee $R/stage3_structure.txt

# Stage 4: pattern matching
yara ../yara/lab_rules.yar . | sort | tee $R/stage4_yara_samples.txt
for f in S4* S5* S6*; do yara -s ../yara/lab_rules.yar $f; done | tee $R/stage4_yara_strings.txt
