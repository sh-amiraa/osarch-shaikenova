# Transcript — Linux (Ubuntu guest `lab01-ubuntu`, host name `dimax`)

Done by: **Dinmukhamed Muratbek** · 2026-12-18 · bash in the VM console (later over SSH from the host).
Every command in the order it was run, including the ones that led nowhere. Long outputs are in `evidence/`; the first part of the search (rows 1–19) was only photographed: the photos are in `evidence/diagnosis-photos.pdf` (pages 1–4) and retyped as text in `evidence/linux-diagnosis-from-photos.txt` — see README, section 5.

Before the fault: `evidence/linux-before-fault.txt` — `ping 8.8.8.8` and `ping google.com` both answered ("it was working on Friday").

## Search

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 1 | `ip link` | enp0s3 `UP` | `enp0s3 … state UP`, `LOWER_UP` | adapter is up and the virtual cable is connected — layer 1 is fine |
| 2 | `ip addr` | an address in **10.0.2.0/24**, marked `dynamic` (DHCP) | `inet 10.0.9.5/24 … scope global enp0s3` — **no `dynamic`** | wrong network: the other VM and the gateway are in 10.0.2.x. No `dynamic` means somebody typed this address in by hand |
| 3 | *(between the photos — not captured)* a ping to 10.0.9.1 | maybe a gateway in this network | no reply (`ip neigh` in row 5 shows 10.0.9.1 `FAILED`) | **dead end:** I guessed a gateway in 10.0.9.x; nothing lives there. Exact command not recorded — the photo gap is noted in README, section 5 |
| 4 | `ping 10.0.9.2` (only the end is in the photo) | — | `4 packets transmitted, 0 received, +4 errors, 100% packet loss` | **dead end**, same guess |
| 5 | `ip neigh` | the gateway with a MAC address | `10.0.9.2 FAILED`, `10.0.9.1 FAILED`, `10.0.2.1 lladdr 52:54:00:12:35:00 REACHABLE` | nobody answers in 10.0.9.x; the real VirtualBox router (10.0.2.1, MAC 52:54:00:…) is on the same wire — layer 2 works, the address is the problem |
| 6 | `ip route` | `default via 10.0.2.1` | only `10.0.9.0/24 dev enp0s3 …` — **no default route** | the machine has no way out of its own (wrong) network |
| 7 | `tracepath 8.8.8.8` | hops towards the internet | `1: send failed` | confirms: nothing leaves the machine |
| 8 | `ping -c 4 8.8.8.8` | replies | `connect: Network is unreachable` | not a DNS problem: even an IP address is unreachable — routing |
| 9 | `resolvectl status` | a DNS server | `Current DNS Server: 10.0.2.1` | DNS is set to 10.0.2.1 — but 10.0.2.1 is not reachable from 10.0.9.5, so names cannot work either |
| 10 | `cat /etc/resolv.conf` | `nameserver 127.0.0.53` (stub) | `nameserver 127.0.0.53` | normal systemd-resolved setup, not the fault |
| 11 | `ping -c 4 10.0.2.1` | reply from the gateway | `connect: Network is unreachable` | the kernel does not even try: 10.0.2.1 is outside 10.0.9.0/24 and there is no route to it |
| 12 | `ping -c 4 10.0.9.2` | — | `Destination Host Unreachable` ×4 | **dead end** again (third try in 10.0.9.x) |
| 13 | `getent hosts google.com` | an IP address | hangs, stopped with Ctrl+C | **dead end:** looks like a DNS fault, but DNS cannot be reached without a route — the real cause is lower |
| 14 | `getent hosts google.com` | — | hangs again, Ctrl+C | repeated the same dead end |
| 15 | `cat /etc/hosts` | only localhost lines | `127.0.0.1 localhost`, `127.0.1.1 dimax`, IPv6 lines | nothing local overrides names — ruled out |
| 16 | `ping -c 4 8.8.8.8` | — | `Network is unreachable` | still the same |
| 17 | `smbclient -L //8.8.8.8 -N` | list of shares | `Command 'smbclient' not found` | **dead end:** wrong target (8.8.8.8 is not a file server) and the tool is not installed |
| 18 | `sudo ufw status` | — | `Status: inactive` | no firewall on this machine — ruled out |
| 19 | `ss -tulpn` | — | only local listeners (53 on 127.0.0.53/54, 323, 22) | nothing unusual listening — ruled out |
| 20 | `ls -l /etc/netplan/` | one installer file | `00-installer-config.yaml`, **modified Dec 18 07:21** | the network config file was changed this morning — exactly when the other pair ran the fault script |
| 21 | `sudo cat /etc/netplan/*.yaml` | `dhcp4: true` | `dhcp4: false`, `addresses: [10.0.9.5/24]`, `via: 10.0.2.1`, DNS `10.0.2.1` | **there it is:** a static address in 10.0.9.0/24 with a gateway in 10.0.2.0/24. The gateway is not in the machine's own network, so the default route can never be installed |

## Proving the cause (temporary fix)

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 22 | `sudo ip addr add 10.0.2.50/24 dev enp0s3` | no output | no output | a second, temporary address in the right network |
| 23 | `sudo ip route add default via 10.0.2.1` | no output | `RTNETLINK answers: File exists` | the default route **already appeared by itself**: as soon as 10.0.2.1 became reachable, the system installed the route from the netplan file. The route in the file was right; the address was wrong |
| 24 | `ping -c 4 8.8.8.8` | replies | 1 reply, 0% loss (stopped with Ctrl+C) | the internet by IP works again |
| 25 | `ping -c 4 8.8.8.8` | replies | 1 reply, 0% loss (Ctrl+C) | same |
| 26 | `ping -c 4 google.com` | replies | 4/4, `142.251.110.113`, 0% loss | names resolve again → **cause proven**: the wrong address, nothing else |
| 27 | `ping -c 4 8.8.8.8` | 4 replies | 4/4, 0% loss | full ping for the record |

## Permanent fix

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 28 | `mkdir -p ~/evidence` and `sudo cat /etc/netplan/00-installer-config.yaml > ~/evidence/linux-netplan-broken.txt` | — | file saved | evidence of the broken config before changing it |
| 29 | `sudo nano /etc/netplan/00-installer-config.yaml` | — | replaced the static block with `dhcp4: true` | back to how the installer set it up: address, gateway and DNS from the network's DHCP, like before the fault |
| 30 | `sudo netplan apply` (first try had a typo pasted after it: `ip addr s…`) | no errors | applied | — |
| 31 | `ip addr show enp0s3` | 10.0.2.x `dynamic` | `inet 10.0.2.5/24 … dynamic` | DHCP gave a correct address |
| 32 | `ip route` | `default via 10.0.2.1` | `default via 10.0.2.1 proto dhcp`, plus `192.168.1.1 via 10.0.2.1` | route out is back; 192.168.1.1 is the DNS server (home router) that VirtualBox passes on |

## After reboot

| # | Command | Expected | Got | Concluded |
|---|---|---|---|---|
| 33 | `sudo reboot` | — | rebooted | — |
| 34 | the long `{ … } > ~/evidence/linux-after-reboot.txt 2>&1` line, pasted together with the next command | file written | `syntax error near unexpected token 'cat'` | **dead end:** two commands got joined into one line when pasting; ran them separately |
| 35 | `{ ip addr; ip route; ping 10.0.2.1; ping 8.8.8.8; ping google.com; cat netplan; } > ~/evidence/linux-after-reboot.txt 2>&1` | all OK | `10.0.2.5/24 dynamic`, `default via 10.0.2.1`, gateway 0% loss, 8.8.8.8 0% loss, google.com 4/4, `dhcp4: true` | **the fix survives a reboot.** (Two `sudo: Authentication failed` lines — I mistyped the password; some pings show fewer than 4 packets because they were interrupted while I typed it; still 0% loss.) |
| 36 | `ssh -p 2222 dima@127.0.0.1` (from the host) | login | logged in, `IPv4 address for enp0s3: 10.0.2.5` | the VM is reachable from the host again through the port forward |
| 37 | `who -b`; `uptime` (appended to the file) | boot after the fix | `system boot 13:00`, `13:23 up 17 min` | booted at ≈13:06 UTC (18:06 Almaty), after the fix at ≈18:04 — the after-reboot test is real. `who -b` is a few minutes earlier because the clock had not synced yet at boot |
