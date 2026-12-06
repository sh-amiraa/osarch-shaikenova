# Lab 7 — CLI dojo
 
Pair: Dinmukhamed + Amira · Started at 02:30, but everything began working at 03:45. · Finished: 04:04
 
Times are the guest's clock (`time /t` in `win-test`). The guest is set to a different time zone than Almaty (03:45 guest = 16:45 Almaty), so the times are correct relative to each other.
 
| # | Challenge | Command | Time |
|---|-----------|---------|------|
| 1 | Print the current folder | `cd` | 03:45 |
| 2 | Create C:\dojo\a\b\c with one command | `mkdir C:\dojo\a\b\c` | 03:46 |
| 3 | Today's date into info.txt | `date /t > C:\dojo\info.txt` | 03:46 |
| 4 | Append the computer name, print the file | `hostname >> C:\dojo\info.txt` then `type C:\dojo\info.txt` | 03:46 |
| 5 | Home folder and computer name from variables | `echo %USERPROFILE% %COMPUTERNAME%` | 03:47 |
| 6 | .exe in System32 starting with "net" | `dir C:\Windows\System32\net*.exe` | 03:47 |
| 7 | Count the .dll files in System32 | `dir /b C:\Windows\System32\*.dll \| find /c /v ""` → 3441 | 03:47 |
| 8 | Only the IPv4 address and default gateway lines | `ipconfig \| findstr "IPv4 Gateway"` | 03:47 |
| 9 | MAC address | `getmac` → 08-00-27-0E-59-44 | 03:47 |
| 10 | Ping the default gateway exactly twice | `ping -n 2 10.0.2.1` | 04:00 |
| 11 | IP of ubuntu.com and which DNS server answered | `nslookup ubuntu.com` (answered by 192.168.1.1) | 03:49 |
| 12 | Route to 8.8.8.8 without name lookups | `tracert -d 8.8.8.8` | 03:49 |
| 13 | Which PID listens on port 135 | `netstat -ano \| findstr :135` → PID 572 | 03:49 |
| 14 | PID to program name | `tasklist /fi "PID eq 572"` → svchost.exe | 04:00 |
| 15 | Start Notepad, end it from the command line | `start notepad` then `taskkill /im notepad.exe` | 03:51 |
| 16 | Every svchost.exe with its services | `tasklist /svc /fi "imagename eq svchost.exe"` | 03:51 |
| 17 | Files in C:\Windows\Logs (and below) changed in the last 7 days | `forfiles /p C:\Windows\Logs /s /d +11/29/2026 /c "cmd /c echo @fdate @path"` | 04:01 |
| 18 | Last boot time, one line (Administrator) | `systeminfo \| findstr /c:"System Boot Time"` → 12/6/2026, 3:43:32 AM | 03:53 |
| 19 | Mirror C:\dojo to C:\dojo-copy, skip *.txt, write a log | `robocopy C:\dojo C:\dojo-copy /MIR /XF *.txt /LOG:C:\dojo-robocopy.log` | 04:02 |
| 20 | Check protected system files without repairing (Administrator) | `sfc /verifyonly` | 04:04 |
 
20 of 20 solved. Challenges 18–20 were run in the Administrator Command Prompt.
 
### Notes on some results
 
- **12:** the route to 8.8.8.8 has **one hop**. Not an error: VirtualBox NAT hides every router between the guest and the internet.
- **11:** the DNS server that answered is 192.168.1.1 (`813Gv2-2.Home`) - the home router; VirtualBox passes the host's DNS to the guest.
- **13 + 14 + 16** agree with each other: PID 572 is `svchost.exe`, and challenge 16 shows that this svchost runs `RpcEptMapper, RpcSs` - the RPC service is what listens on port 135.
- **17:** `ERROR: Access is denied for "C:\Windows\Logs\MeasuredBoot\"` - that folder needs Administrator; the rest of the tree was listed.
- **19:** proof that `/XF *.txt` worked: the log shows `Files: 1 total, 0 copied, 1 skipped` (info.txt, 34 bytes), and `dir /s /b C:\dojo-copy` lists only `a`, `a\b`, `a\b\c` and `evidence` - no info.txt.
- **20:** *"Windows Resource Protection did not find any integrity violations."* - every protected system file matches its original version, nothing is damaged, so no repair (`sfc /scannow`) is needed.
 
## Read the help
 
- **17: `forfiles /?`** - the switch is **`/D`**: *"Selects files with a last modified date greater than or equal to (+) … the specified date using the MM/dd/yyyy format"*. So "the last 7 days" is `/D +11/29/2026` (today is 12/06/2026). The help also showed that `/D -7` would do the opposite - files **older** than 7 days - and that the date must be **MM/dd/yyyy** (the example `FORFILES /D +12/6/2026`). `/S` recurses into subfolders, `/P` sets the starting folder, `@fdate @path` in `/C` prints the date and the full path.
- **19: `robocopy /?`** - three switches: **`/MIR`** *"MIRror a directory tree (equivalent to /E plus /PURGE)"*; **`/XF`** *"eXclude Files matching given names/paths/wildcards"* → `/XF *.txt`; **`/LOG:file`** *"output status to LOG file"*.
 
## Five hardest
 
[evidence/output-for-five-hardest.txt](evidence/output-for-five-hardest.txt) - output of challenges **7, 13, 14, 17 and 19**, appended with `>>`, each under a `===` header line. For 19 the log of the real run is included (running robocopy again would copy nothing, because everything is already mirrored).
 
## What did not work the first time
 
1. **10 and 14 - I copied the placeholder.** I typed `ping -n 2 <10.0.2.1>` with the angle brackets: `The syntax of the command is incorrect.` In cmd, `<` is input redirection, not part of the address. For 14 I ran `tasklist /fi "PID eq 1234"` with an example PID instead of my own 572: `No tasks are running which match the specified criteria.`
2. **17 - wrong date format.** `forfiles … /d +29.11.2026` gave `ERROR: Invalid date specified.` Reading `forfiles /?` showed the format is `MM/dd/yyyy`, and that the `+` sign means "on or after". `/d +11/29/2026` worked.
3. **19 - where the log goes.** The log is written to `C:\dojo-robocopy.log`, outside `C:\dojo`, so robocopy does not try to copy the file it is writing at the same time.

## AI use
Claude (AI): README formatting
