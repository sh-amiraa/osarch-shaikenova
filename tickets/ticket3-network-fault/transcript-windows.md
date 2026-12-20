# Transcript — Windows (guest `lab02-windows`, host name `DESKTOP-F2Q5IDF`)

Done by: **Amira Shaikenova** · 2026-12-18 · Command Prompt (Administrator for the fix).
Every command in the order it was run, including the ones that led nowhere. Rows 1–13 were only photographed: the photos are in `evidence/diagnosis-photos.pdf` (pages 5–11) and retyped as text in `evidence/windows-diagnosis-from-photos.txt` — see README, section 5.

Before the fault: `evidence/windows-before-fault.txt` — `ping 8.8.8.8` and `ping google.com` both answered (this check was run in PowerShell, before the session rule "CMD only" applied).

## Search

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | `netsh interface show interface` | Ethernet Enabled, Connected | `Enabled  Connected  Dedicated  Ethernet` | adapter is on and connected — layer 1 fine |
| 2 | `ipconfig /all` | 10.0.2.x, gateway 10.0.2.1, DNS | `DHCP Enabled: Yes`, but **`Autoconfiguration IPv4 Address 169.254.31.193`**, mask 255.255.0.0, **no gateway**, DNS `fec0:0:0:ffff::1/2/3` | 169.254.x.x (APIPA) is what Windows gives itself when **DHCP did not answer**. The DNS entries are the "no DNS received" placeholders. DHCP is on but failing |
| 3 | `route print` | `0.0.0.0` via 10.0.2.1 | only 127.x, 169.254.x, 224.x, 255.x routes, **no 0.0.0.0** | no default route — follows from the missing DHCP lease |
| 4 | `ip neigh` | — | `'ip' is not recognized…` | **dead end:** a Linux command typed in CMD |
| 5 | `ip route` | — | `'ip' is not recognized…` | same mistake |
| 6 | `arp -a` | the gateway | `10.0.2.1  52-54-00-12-35-00  dynamic` (on interface 169.254.31.193) | the VirtualBox router **is** on the wire and answers — the network outside the VM works; the problem is inside this machine |
| 7 | `tracert 8.8.8.8` | hops | `1  Transmit error: code 1231` | nothing can be sent out |
| 8 | `ping 8.8.8.8` | replies | `PING: transmit failed. General failure.` ×4 | not DNS: even an IP fails, and "transmit failed" means the packet does not leave the machine |
| 9 | `nslookup google.com` | an address | `Server: UnKnown, Address: fec0:0:0:ffff::1` — `No response from server` | **dead end:** looks like DNS, but there is no real DNS server and no way out — a consequence, not the cause |
| 10 | `type C:\Windows\System32\drivers\etc\hosts` | only comments | only the default comments | nothing local overrides names — ruled out |
| 11 | `net use` | — | `There are no entries in the list.` | no mapped network drives |
| 12 | `net view \\8.8.8.8` | — | `System error 53 … network path was not found` | **dead end:** 8.8.8.8 is not a file server; a wrong test for "the shared folder" |
| 13 | `netsh advfirewall show allprofiles` | firewall on, normal policy | all three profiles `ON`, `BlockInbound,AllowOutbound` | the firewall looks normal at profile level — I first concluded "not the firewall". That was wrong: one rule can block outbound traffic even when the profile says AllowOutbound (see row 19) |
| 14 | `ipconfig /renew` (first try) | a new lease | output stopped after `Windows IP Configuration` | **dead end:** I had clicked in the window — the title said `Select`, and CMD pauses output in selection mode. Pressed Esc |
| 15 | `ipconfig /renew` | 10.0.2.x | `unable to contact your DHCP server. Request has timed out.` | the DHCP Client service **is running** (otherwise the error would be "service is not running"), and the DHCP server exists (the Ubuntu VM got 10.0.2.5 from it). So the exchange is blocked **on this machine** → look at firewall rules |
| 16 | `mkdir C:\ticket3\evidence` | — | created | — |
| 17 | `netsh advfirewall firewall show rule name=all > C:\ticket3\evidence\win-fw-rules.txt` | — | file with **493 rules** | all rules saved to text, too many to read on screen |
| 18 | `findstr /n /i "Block" C:\ticket3\evidence\win-fw-rules.txt` | few or no Block rules | **one** line: `48:Action: Block` | exactly one blocking rule among 493 — suspect |
| 19 | `more +34 C:\ticket3\evidence\win-fw-rules.txt` | the rule above line 48 | `Delivery Optimization (Outbound)`: Enabled Yes, **Direction Out**, Protocol **Any**, RemoteIP **Any**, **Action Block** | a rule that blocks **all outgoing traffic**, named to look like a Windows system rule (real Delivery Optimization rules are inbound Allow rules) |
| 20 | `netsh advfirewall firewall show rule name="Delivery Optimization (Outbound)" verbose` | a Program/Service field if it targets one program | **no Program/Service field**, `Rule source: Local Setting` | it applies to every program, and it was added locally — not shipped with Windows. **There it is** |

## Proving the cause (temporary fix)

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 21 | `… show rule name="Delivery Optimization (Outbound)" verbose > C:\ticket3\evidence\win-fw-bad-rule.txt` | — | saved | evidence of the rule before changing it |
| 22 | `netsh advfirewall firewall set rule name="Delivery Optimization (Outbound)" new enable=no` | `Updated 1 rule(s).` | `Updated 1 rule(s). Ok.` | rule switched off, not yet deleted |
| 23 | `ipconfig /renew` | 10.0.2.x | at once: `IPv4 10.0.2.3`, mask 255.255.255.0, `Default Gateway 10.0.2.1` | DHCP works as soon as the rule is off |
| 24 | `ipconfig \| findstr "IPv4 Gateway"` | 10.0.2.x, 10.0.2.1 | `10.0.2.3`, `10.0.2.1` | — |
| 25 | `ping -n 4 8.8.8.8` | replies | 4/4, 75 ms, 0% loss | internet by IP works |
| 26 | `nslookup google.com` | addresses | `Server 813Gv2-2.Home, 192.168.1.1`, google.com → 142.251.110.x | names resolve → **cause proven** |

## Permanent fix and after reboot

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 27 | `netsh advfirewall firewall delete rule name="Delivery Optimization (Outbound)"` | `Deleted 1 rule(s).` | deleted | the rule should not exist at all; the firewall itself stays **on** |
| 28 | `shutdown /r /t 0` | — | rebooted | — |
| 29 | `systeminfo \| findstr /c:"System Boot Time" > …\win-after-reboot.txt` | boot after the fix | `12/18/2026, 5:55:02 AM` | booted after the fix (≈5:53 guest time) — the test below is after a real reboot |
| 30 | `ipconfig /all >> …` | 10.0.2.x from DHCP | `10.0.2.3`, `Lease Obtained 5:55:07`, gateway `10.0.2.1`, DNS `192.168.1.1` | DHCP works on its own right after boot |
| 31 | `ping -n 4 10.0.2.1 >> …` | replies | 4/4, <1 ms | gateway reachable |
| 32 | `ping -n 4 8.8.8.8 >> …` | replies | 4/4, 75 ms | internet by IP |
| 33 | `nslookup google.com >> … 2>&1` | addresses | google.com → 142.251.20.x | names resolve |
| 34 | `netsh advfirewall firewall show rule name="Delivery Optimization (Outbound)" >> …` | no such rule | `No rules match the specified criteria.` | the rule did not come back after the reboot — **the fix survives a reboot** |
