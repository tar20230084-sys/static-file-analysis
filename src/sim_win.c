#include <stdio.h>
/* Harmless training sample: these strings are inert text used only as
   static-analysis indicators. The program never uses them. */
static const char *indicators[] = {
  "http://update-check.example.invalid/gate.php",
  "Mozilla/5.0 (Windows NT 10.0; Win64; x64) TrainingAgent/1.0",
  "Software\\Microsoft\\Windows\\CurrentVersion\\Run",
  "cmd.exe /c whoami",
  "C:\\Users\\Public\\svc_update.tmp",
  "STATIC-LAB-MARKER-2026",
  NULL
};
int main(void) { int n = 0; while (indicators[n]) n++;
  printf("Training sample: %d inert strings\n", n); return 0; }
