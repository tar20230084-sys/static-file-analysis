#!/usr/bin/env bash
# False-positive test: run the rules on the first 500 entries of /usr/bin, one file at a time.
# (A recursive scan of all 3,690 entries made a 4 GB / 2 vCPU VM unresponsive.)
cd ~/static_lab/samples
ls /usr/bin | head -500 | sed 's|^|/usr/bin/|' > /tmp/list.txt
for f in $(cat /tmp/list.txt); do yara ../yara/lab_rules.yar $f 2>/dev/null; done \
  | cut -d' ' -f1 | sort | uniq -c | tee ../reports/stage4_yara_usrbin.txt
