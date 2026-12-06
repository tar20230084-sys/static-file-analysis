rule SIM_Indicator_Strings
{
  meta:
    description = "Planted training indicators: URL, run key, commands"
  strings:
    $url  = "update-check.example.invalid" ascii
    $run  = "CurrentVersion\\Run" ascii nocase
    $cmd  = "cmd.exe /c" ascii nocase
    $wget = "wget http" ascii
    $cron = "/etc/cron.d/" ascii
    $mark = "STATIC-LAB-MARKER" ascii
  condition:
    $mark or 2 of ($url, $run, $cmd, $wget, $cron)
}

rule UPX_Packed_PE
{
  meta:
    description = "UPX section names and magic inside a Windows PE file"
  strings:
    $s0 = "UPX0"
    $s1 = "UPX1"
    $magic = "UPX!"
  condition:
    uint16(0) == 0x5A4D and $s0 and $s1 and $magic
}

rule EICAR_Test_File
{
  meta:
    description = "Standard EICAR antivirus test file"
  strings:
    $e = "EICAR-STANDARD-ANTIVIRUS-TEST-FILE"
  condition:
    $e and filesize < 128
}

rule Generic_URL_Weak
{
  meta:
    description = "Deliberately weak rule: matches any http or https URL"
  strings:
    $h = /https?:\/\/[a-z0-9.\-]+/ nocase
  condition:
    $h
}
