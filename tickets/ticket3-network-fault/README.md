# Ticket 3 — The intern cannot see the shared folder

Pair: **Dinmukhamed Muratbek** (Linux — `lab01-ubuntu`) + **Amira Shaikenova** (Windows — `lab02-windows`) · 2026-12-18
Both VMs on one VirtualBox NAT Network, 10.0.2.0/24, gateway 10.0.2.1. Faults were planted by another pair with the encrypted scripts `t3-linux.sh` and `t3-windows.ps1`.

## 1. What was asked

> **From:** Madina S. (Accounts) · **Subject:** internet not working on the new machines
>
> "The intern cannot open the shared folder and says the internet is broken. I checked on my machine and everything is fine. Both new computers have the problem. It was working on Friday. Please fix today, we have reporting."

## 2. What was actually needed

What the message already tells us:
- **"It was working on Friday"** — something changed on these machines. We had proof that it worked: `evidence/linux-before-fault.txt` and `evidence/windows-before-fault.txt`, saved before the fault scripts ran.
- **"My machine is fine"** — the office network and the internet itself work. Later confirmed twice: the VirtualBox router answered ARP on both machines, and the Ubuntu VM got a DHCP address from the same network the Windows VM could not.
- **"Both new computers"** — but that does not mean one shared cause. They turned out to be **two different faults**.

What it gets wrong: **"the internet is broken"**. The internet was never broken; each machine had lost its own way out of the office network. On both machines the error messages talked about names (`Temporary failure in name resolution`-style hangs, `No response from server`), but DNS was never the cause.

What was missing, and what we assumed:
- **Which shared folder, on which server?** Not said. Our lab has no file server, so — as the brief says — the "shared folder" stands for any network resource. Our target: each VM reaches its gateway, the internet by IP and by name, and still does after a restart.
- **When exactly it stopped, and what was installed or changed since Friday?** Not said. We found it from the evidence instead (the netplan file's modification time; a locally added firewall rule).

## 3. What I did

We worked from the bottom up on each machine — adapter, address, gateway, route, internet by IP, names, local overrides, firewall — and wrote every command into the transcript as we went, dead ends included.

**Linux** — [transcript-linux.md](transcript-linux.md) (Dinmukhamed)
The adapter was up, but `ip addr` showed **10.0.9.5/24** without `dynamic`, and `ip route` had **no default route**. After a few dead ends (pinging guessed gateways in 10.0.9.x, `getent` hanging on DNS), `/etc/netplan/00-installer-config.yaml`, modified that morning at 07:21, showed the cause.
- **Root cause:** DHCP was switched off and a static address in **10.0.9.0/24** was written in, with the gateway **10.0.2.1** — which is not in that network. A gateway outside your own network can never be used, so no default route was installed, and DNS (also 10.0.2.1) was unreachable too.
- **Proof:** adding a temporary address 10.0.2.50/24 made the system install the route from the file by itself (`RTNETLINK answers: File exists`), and `ping 8.8.8.8` / `ping google.com` answered at once.
- **Fix:** the netplan file back to `dhcp4: true`, `netplan apply` → 10.0.2.5/24 `dynamic`, `default via 10.0.2.1`.
- **After reboot:** address, route, gateway, 8.8.8.8 and google.com all OK; `uptime` shows the boot was after the fix (`evidence/linux-after-reboot.txt`). SSH from the host works again.

**Windows** — [transcript-windows.md](transcript-windows.md) (Amira)
The adapter was connected, DHCP was enabled, but the address was **169.254.31.193** (APIPA — DHCP never answered) with no gateway. `arp -a` still saw the VirtualBox router, so the network outside was fine. `ipconfig /renew` → *"unable to contact your DHCP server. Request has timed out"*: the DHCP service was running, so something was blocking it. `netsh advfirewall show allprofiles` looked normal (`AllowOutbound`) — misleading. Saving all **493** firewall rules to a file and searching for `Block` found exactly **one**.
- **Root cause:** a firewall rule named **"Delivery Optimization (Outbound)"** — Direction Out, Protocol Any, RemoteIP Any, no program, `Rule source: Local Setting`, **Action Block** — blocked every outgoing packet, including the DHCP request. The name imitates a Windows system rule.
- **Proof:** disabling the rule → `ipconfig /renew` got 10.0.2.3 / gateway 10.0.2.1 immediately; ping and `nslookup` worked.
- **Fix:** the rule deleted with `netsh advfirewall firewall delete rule …`; the firewall itself stays **on**.
- **After reboot:** boot time 5:55 (after the fix), DHCP lease at 5:55:07, gateway, 8.8.8.8 and google.com OK, and `No rules match` — the rule did not come back (`evidence/win-after-reboot.txt`).

**Which shell made the fault easier to find: bash.** On Linux the cause was visible in plain text in two commands: `ip addr` showed the address had no `dynamic` flag and `ip route` showed no default route, and the whole network configuration lives in one short text file that `cat` prints. On Windows the cause was one rule hidden among 493; `netsh advfirewall show allprofiles` showed a normal-looking `AllowOutbound` policy, and CMD has no `grep` with context, so we had to save everything to a file, use `findstr /n` to get the line number, and `more +34` to read the lines above it.

## 4. Evidence

| File | What it proves |
|---|---|
| [evidence/linux-before-fault.txt](evidence/linux-before-fault.txt) | Ubuntu reached 8.8.8.8 and google.com before the fault — "it was working on Friday" |
| [evidence/windows-before-fault.txt](evidence/windows-before-fault.txt) | the same for Windows (run in PowerShell, before the session) |
| [evidence/linux-netplan-broken.txt](evidence/linux-netplan-broken.txt) | the network config as the fault left it: `dhcp4: false`, `10.0.9.5/24`, gateway `10.0.2.1` |
| [evidence/linux-after-reboot.txt](evidence/linux-after-reboot.txt) | after the fix and a reboot: `10.0.2.5/24 dynamic`, `default via 10.0.2.1`, gateway / 8.8.8.8 / google.com answer, `dhcp4: true`, `uptime` proving the reboot |
| [evidence/win-fw-rules.txt](evidence/win-fw-rules.txt) | all 493 Windows firewall rules at the time of the search — only one `Action: Block` (line 48) |
| [evidence/win-fw-bad-rule.txt](evidence/win-fw-bad-rule.txt) | the blocking rule in detail (`verbose`): Out, Any, no program, `Local Setting`, Block |
| [evidence/win-after-reboot.txt](evidence/win-after-reboot.txt) | after the fix and a reboot: boot time, DHCP address 10.0.2.3 and lease time, gateway / 8.8.8.8 / google.com answer, the rule is gone |
| [evidence/diagnosis-photos.pdf](evidence/diagnosis-photos.pdf) | photos of the screen for the first part of the search on both machines (Linux rows 1–19, Windows rows 1–13) — the original record, because those outputs were not saved as text at the time (see section 5) |
| [evidence/linux-diagnosis-from-photos.txt](evidence/linux-diagnosis-from-photos.txt) | the Linux photos (PDF pages 1–4) **retyped as text**, marked as a transcription, with the gap between two photos marked |
| [evidence/windows-diagnosis-from-photos.txt](evidence/windows-diagnosis-from-photos.txt) | the Windows photos (PDF pages 5–11) **retyped as text**, marked as a transcription |

## 5. What I would do differently

- **Save output as text from the very first command.** We photographed the screen for the first part of the search and only later started redirecting into `evidence/`; we retyped the photos into text afterwards, but a retyped file is weaker evidence than real output, and one command on Linux fell between two photos and is lost. Next time: `… | tee evidence/…` (Linux) and `> evidence\…` (Windows) from command one.
- **Linux: read `ip addr` properly before guessing.** The missing `dynamic` flag and the wrong network were visible in row 2. Instead I spent three pings guessing a gateway in 10.0.9.x and two `getent` attempts on DNS before looking at where the address came from (`/etc/netplan/`). Next time: wrong address with no `dynamic` → go straight to the netplan files.
- **Windows: do not trust the firewall summary.** `show allprofiles` said `AllowOutbound`, and we treated the firewall as ruled out. One explicit Block rule overrides that policy. Next time, when DHCP times out but the service runs: `netsh advfirewall firewall show rule name=all > file` and `findstr /n Block` right away. Also: no Linux commands (`ip neigh`) in CMD, and no `net view \\8.8.8.8` — that is not a file server.

Ai use: Claude for file formatting
