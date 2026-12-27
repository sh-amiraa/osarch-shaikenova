# Lab 9 — The help-system scavenger hunt

**Pair:** [Your name & partner's name]  
**Driver first half:** [Name]  
**Machine:** Windows (PowerShell 7 / CMD)  
**Date:** 2026-12-27  

## What I did

I worked through all 15 questions in PowerShell 7 using only the built-in help tools (`Get-Command`, `Get-Help`, `Get-Alias`, `Get-Member`, and `about_*` topics), then repeated Q1, Q2, and Q3 in CMD.

### Q1 — Stop a service
**Answer:** The cmdlet is `Stop-Service`. The parameter that stops a service even when other services depend on it is `-Force`.  
**Path:** `Get-Command -Verb Stop` → `Get-Help Stop-Service -Examples` → `Get-Help Stop-Service -Parameter Force`

```powershell
Get-Help Stop-Service -Parameter Force
# -Force [<System.Management.Automation.SwitchParameter>]
# Forces the cmdlet to stop a service even if that service has dependent services.
```

### Q2 — List folder contents recursively
**Answer:** The cmdlet is `Get-ChildItem`. The parameter that makes it go into every subfolder is `-Recurse`.  
**Path:** `Get-Command -Noun Item` → `Get-Command *ChildItem*` → `Get-Help Get-ChildItem -Examples` → `Get-Help Get-ChildItem -Parameter Recurse`  
**Note:** I first tried `Get-Command -Noun Item`, which showed 9 item cmdlets but not `Get-ChildItem`, so I searched with `Get-Command *ChildItem*`.

### Q3 — Show hidden files
**Answer:** There are two ways shown in the local help: `-Force` (shows hidden and system items along with regular ones) and `-Hidden` (shows only hidden items). You can also use `-Attributes Hidden`.  
**Path:** `Get-Help Get-ChildItem -Full` → `Get-Help Get-ChildItem -Full | more` → `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Examples`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20`  
**Path:** `Get-Help Get-WinEvent -Examples` → `Get-Help Get-WinEvent -Full | more`

```powershell
Get-WinEvent -LogName System -MaxEvents 20
```

### Q5 — Does `Get-Process -Name` accept wildcards?
**Answer:** Yes. The line of help that confirms it is:  
> `Accept wildcard characters?  true`  
(And the description also says: *"You can specify multiple process names separated by commas and use wildcard characters."*)  
**Path:** `Get-Help Get-Process -Full | more` → `Get-Help Get-Process -Parameter Name`

### Q6 — What is `gci` and its other aliases?
**Answer:** `gci` is an alias for `Get-ChildItem`. All aliases for `Get-ChildItem` on this machine are: `dir`, `gci`, and `ls`.  
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — List every cmdlet whose noun is `Item`
**Answer:** There are **9** cmdlets whose noun is `Item`:  
`Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.  
**Path:** `Get-Command -Noun Item`

### Q8 — Approved verb for creating a new user
**Answer:** The verb should be **`New`** (for example, `New-LocalUser`), not `Create`. The command that shows the list of approved verbs is `Get-Verb`.  
**Path:** `Get-Command -Verb New` → `Get-Command Get-Verb` → `Get-Help Get-Verb -Examples`

### Q9 — Process memory properties
**Answer:** Using `Get-Process | Get-Member`, memory properties include `WorkingSet` / `WorkingSet64` (`WS`), `PagedMemorySize` / `PagedMemorySize64` (`PM`), `NonpagedSystemMemorySize` / `NonpagedSystemMemorySize64` (`NPM`), `VirtualMemorySize` / `VirtualMemorySize64` (`VM`), and `PrivateMemorySize` / `PrivateMemorySize64`.  
**Path:** `Get-Process | Get-Member` → `Get-Process | Select-Object -First 3`

### Q10 — Full type name of `Get-Service` objects
**Answer:** `System.Service.ServiceController#StartupType` (shown in `Get-Member` output).  
**Path:** `Get-Service | Get-Member`

### Q11 — Comparison operators `about_` topic
**Answer:** The topic is `about_Comparison_Operators`. The operator that compares two strings case-sensitively for equality is **`-ceq`**.  
**Path:** `Get-Help about_*` → `Get-Help about_Comparison_Operators`

### Q12 — Test TCP port 443 on example.com
**Answer:** The cmdlet is `Test-NetConnection` (alias `TNC`). The command is:  
```powershell
Test-NetConnection -ComputerName example.com -Port 443
```
**Path:** `Get-Command *NetConnection*` → `Get-Command *TCP*` → `Get-Help Test-NetConnection -Examples` → `Get-Help Test-NetConnection -Full`  
**Note:** `Get-Help Test-NetConnection -Examples` returned only a partial `REMARKS` block saying help files were not found for that module, so I used `-Full` to read the syntax and parameter names.

### Q13 — What `-WhatIf` does and which `about_` topic explains it
**Answer:** `-WhatIf` shows what would happen if the cmdlet runs, without actually running it. The `about_` topic that explains it (as a common parameter) is `about_CommonParameters`.  
**Path:** `Get-Command -ParameterName WhatIf` → `Get-Help about_*`

### Q14 — Export objects to CSV without overwriting
**Answer:** The cmdlet is `Export-Csv`. The parameter that stops it from overwriting an existing file is **`-NoClobber`**.  
**Path:** `Get-Command *CSV*` → `Get-Help Export-Csv -Examples` → `Get-Help Export-Csv -Full | more` → `Get-Help Export-Csv -Parameter NoClobber`

### Q15 — Execution policy
**Answer:** The execution policy on this machine right now is **`RemoteSigned`** (set at the `LocalMachine` scope; all other scopes are `Undefined`). The cmdlet that changes it is `Set-ExecutionPolicy`, and the parameter value that changes it only for your user is **`-Scope CurrentUser`**.  
**Path:** `Get-ExecutionPolicy` → `Get-ExecutionPolicy -List` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Examples` → `Get-Help Set-ExecutionPolicy -Full`

---

## CMD Comparison (Q1, Q2, Q3)

### Q1 — Stop a service in CMD
* **CMD command:** `sc stop <service name>` or `net stop <service>`
* **Help read:** `sc /?`, `sc stop /?`, `net help stop`
* **What I could not find:** `sc stop /?` did not show help — it tried to open a service literally named `/?` and returned `[SC] OpenService FAILED 123`. Neither `sc /?` nor `net help stop` gave a single parameter like PowerShell's `-Force` to stop a service together with dependent services.

### Q2 — List folder contents recursively in CMD
* **CMD command:** `dir /S`
* **Help read:** `help dir`, `dir /?`
* **What I could not find:** The recursive switch `/S` was easy to find in `dir /?` (`Displays files in specified directory and all subdirectories`), though there are no usage examples like PowerShell's `-Examples`.

### Q3 — Show hidden files in CMD
* **CMD command:** `dir /A:H` (or `dir /AH`)
* **Help read:** `dir /?`
* **What I could not find:** `dir /?` clearly explains `/A` with `H` for hidden files, so this worked fine, but unlike PowerShell it returns plain text instead of objects and does not explain multiple ways like `-Force` vs `-Hidden`.

---

## Result

All 15 PowerShell questions were answered with complete command paths from local help. Three questions (Q1, Q2, Q3) were repeated in CMD and saved in `evidence/cmd-equivalents.txt`.

## What did not work the first time

In **Q12**, running `Get-Help Test-NetConnection -Examples` showed only a short `REMARKS` message saying the help files could not be found for that module. It turned out I had to use `Get-Help Test-NetConnection -Full` to inspect the parameter sets (`-ComputerName` and `-Port`) directly.  
In **Q1 (CMD)**, running `sc stop /?` failed with `[SC] OpenService FAILED 123: The filename, directory name, or volume label syntax is incorrect` because `sc` treated `/?` as a service name instead of a help flag. I used `net help stop` instead to check service stop syntax.

## Which shell's help was harder to use

CMD's help system was much harder to use than PowerShell's. In PowerShell, I could discover unknown commands systematically with `Get-Command -Verb`, `Get-Command -Noun`, or wildcards like `Get-Command *CSV*`, and then read consistent `-Examples` and `-Parameter` pages. In CMD, help is split between different tools with inconsistent syntax: `dir /?` and `help dir` worked, while `sc /?` printed an `ERROR: Unrecognized command` line before showing usage, and `sc stop /?` failed completely with `OpenService FAILED 123` because it treated `/?` as a service name. PowerShell also lets me inspect what a command actually returns using `Get-Member`, which showed exact process memory properties (`WorkingSet64`, `PagedMemorySize64`) and the `System.Service.ServiceController#StartupType` type name, whereas CMD only outputs plain text. Finally, PowerShell's `-Examples` section gave practical ready-to-run commands for almost every cmdlet, while `dir /?` and `net help stop` in CMD only listed terse flags with no real examples.

## Evidence

- `evidence/cmd-equivalents.txt` — proves the CMD help outputs for Q1 (`sc /?`, `sc stop /?`, `net help stop`), Q2 (`help dir`, `dir /?`), and Q3 (`dir /?`).
