# Lab 9 — The help-system scavenger hunt

**Pair:** Dinmukhamed + Amira    
**Machine:** Windows (PowerShell 7 / CMD)  
**Date:** 27.12.2026   

## What I did

I completed all 15 questions in PowerShell 7 using only local help tools (`Get-Command`, `Get-Help`, `Get-Alias`, `Get-Member`, and `about_*` topics), then repeated Q1, Q2, and Q3 in CMD.

### Q1 — Stop a service
**Answer:** The cmdlet is `Stop-Service`. The parameter that forces it to stop even when other services depend on it is `-Force`.  
**Path:** `Get-Command -Verb Stop` → `Get-Help Stop-Service -Examples` → `Get-Help Stop-Service -Parameter Force`

### Q2 — List folder contents recursively
**Answer:** The cmdlet is `Get-ChildItem`. The parameter that makes it go into every subfolder is `-Recurse`.  
**Path:** `Get-Command -Noun Item` → `Get-Command *ChildItem*` → `Get-Help Get-ChildItem -Examples` → `Get-Help Get-ChildItem -Parameter Recurse`  
**Note:** `Get-Command -Noun Item` returned 9 item cmdlets without `Get-ChildItem`, so I searched with `Get-Command *ChildItem*`.

### Q3 — Show hidden files
**Answer:** Built-in help shows `-Force` (includes hidden and system items with normal ones) and `-Hidden` (shows only hidden items); `-Attributes Hidden` is also documented in `-Full`.  
**Path:** `Get-Help Get-ChildItem -Full` → `Get-Help Get-ChildItem -Full | more` → `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Examples`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`  
**Path:** `Get-Help Get-WinEvent -Examples` → `Get-Help Get-WinEvent -Full | more` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — Does `Get-Process -Name` accept wildcards?
**Answer:** Yes. The line in help is: `Accept wildcard characters?  true`.  
**Path:** `Get-Help Get-Process -Full | more` → `Get-Help Get-Process -Parameter Name`

### Q6 — What is `gci` and its other aliases?
**Answer:** `gci` is an alias for `Get-ChildItem`. The other aliases on this machine are `dir` and `ls` (`dir`, `gci`, `ls` in total).  
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — List every cmdlet whose noun is `Item`
**Answer:** There are 9 cmdlets: `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.  
**Path:** `Get-Command -Noun Item`

### Q8 — Approved verb for creating a new user
**Answer:** Use `New` (not `Create`). Filtering `Get-Verb` for `New,Create` returned only `New` (`Create` is not an approved verb). `Get-Verb` shows the approved verbs list.  
**Path:** `Get-Command -Verb New` → `Get-Command Get-Verb` → `Get-Help Get-Verb -Examples` → `Get-Verb | Where-Object Verb -in New,Create`

### Q9 — Process memory properties
**Answer:** Memory properties include `WorkingSet` / `WorkingSet64` (`WS`), `PagedMemorySize` / `PagedMemorySize64` (`PM`), `NonpagedSystemMemorySize` / `NonpagedSystemMemorySize64` (`NPM`), `VirtualMemorySize` / `VirtualMemorySize64` (`VM`), and `PrivateMemorySize` / `PrivateMemorySize64`.  
**Path:** `Get-Process | Get-Member` → `Get-Process | Select-Object -First 3`

### Q10 — Full type name of `Get-Service` objects
**Answer:** `System.Service.ServiceController#StartupType` (as printed by `Get-Member` in this PowerShell 7 session).  
**Path:** `Get-Service | Get-Member`  
**Note:** I did not inspect `Get-Help Get-Service -Full` (`OUTPUTS`) in this transcript, so the report keeps the exact type string observed from `Get-Member`.

### Q11 — Comparison operators `about_` topic
**Answer:** The topic is `about_Comparison_Operators`. The case-sensitive equality operator is `-ceq`.  
**Path:** `Get-Help about_*` → `Get-Help about_Comparison_Operators`

### Q12 — Test TCP port 443 on example.com
**Answer:** `Test-NetConnection -ComputerName example.com -Port 443` (alias `TNC`).  
**Path:** `Get-Command *NetConnection*` → `Get-Command *TCP*` → `Get-Help Test-NetConnection -Examples` → `Get-Help Test-NetConnection -Full`  
**Note:** `-Examples` only printed a `REMARKS` message saying local help files were missing for that module, so I used `-Full`.

### Q13 — What `-WhatIf` does and which `about_` topic explains it
**Answer:** `-WhatIf` (alias `wi`) displays a message describing what the command would do instead of executing it. It is explained in `about_CommonParameters` (under Risk management parameters).  
**Path:** `Get-Command -ParameterName WhatIf` → `Get-Help about_*` → `Get-Help about_CommonParameters | more` → `Get-Help about_CommonParameters | Select-String -Pattern "WhatIf" -Context 0,3`

### Q14 — Export objects to CSV without overwriting
**Answer:** `Export-Csv`, with `-NoClobber`.  
**Path:** `Get-Command *CSV*` → `Get-Help Export-Csv -Examples` → `Get-Help Export-Csv -Full | more` → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — Execution policy
**Answer:** Current policy is `RemoteSigned` (`LocalMachine`; other scopes are `Undefined`). `Set-ExecutionPolicy` changes it, and `-Scope CurrentUser` changes it only for the current user.  
**Path:** `Get-ExecutionPolicy` → `Get-ExecutionPolicy -List` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Examples` → `Get-Help Set-ExecutionPolicy -Full`

## CMD Comparison (Q1, Q2, Q3)

### Q1 — Stop a service in CMD
* **CMD command:** `sc stop <service name>` or `net stop <service>`
* **Help read:** `sc /?`, `sc stop /?`, `net help stop`
* **What I could not find:** `sc stop /?` failed with `OpenService FAILED 123` instead of showing help, and CMD help did not list a single switch equivalent to `-Force` for dependent services.

### Q2 — List folder contents recursively in CMD
* **CMD command:** `dir /S`
* **Help read:** `help dir`, `dir /?`
* **What I could not find:** `/S` was documented in `dir /?`, but there were no ready-to-run examples.

### Q3 — Show hidden files in CMD
* **CMD command:** `dir /A:H` (or `dir /AH`)
* **Help read:** `dir /?`
* **What I could not find:** `/A` with `H` was clear, though CMD returns plain text rather than typed objects.

## Result

All 15 PowerShell questions were answered with command paths from local help, Q1–Q3 were checked in CMD, and the outputs were saved in `evidence/cmd-equivalents.txt`.

## What did not work the first time

In Q12, `Get-Help Test-NetConnection -Examples` had no installed help page, so I switched to `-Full`. In CMD for Q1, `sc stop /?` returned `OpenService FAILED 123` because `sc` treated `/?` as a service name, so I used `net help stop`.

## Which shell's help was harder to use

CMD's help was noticeably harder to use than PowerShell's. In PowerShell, I could discover commands systematically with `Get-Command -Verb`, `Get-Command -Noun`, or wildcards, then read consistent `-Examples` and `-Parameter` sections. In CMD, help behavior was inconsistent across tools: `dir /?` worked cleanly, `sc /?` printed `ERROR: Unrecognized command` before usage, and `sc stop /?` failed with `OpenService FAILED 123`. PowerShell also let me inspect output types and memory properties with `Get-Member`, whereas CMD only returned plain text. Finally, examples were uneven in CMD: `sc /?` included `EXAMPLE` and `SYNTAX EXAMPLES` sections, while `dir /?`, `help dir`, and `net help stop` had no usage examples.

## Evidence

- `evidence/cmd-equivalents.txt` — full CMD help outputs for Q1 (`sc /?`, `sc stop /?`, `net help stop`), Q2 (`help dir`), and Q3 (`dir /?`).
