# Lab 8 — Bandit 0–12, and my first bash script
Pair: Dinmukhamed + Amira · Date: 12.12.2026

## Levels

| Level | Command | Reasoning (one sentence) |
|-------|---------|--------------------------|
| 0 → 1 | `ls -la`, then `cat readme` | The level page says the password is in a file called `readme` in the home folder, and `ls -la` showed it there. |
| 1 → 2 | `ls -la`, then `cat ./-` | The file is named `-`, and `cat -` reads standard input instead, so I gave a path starting with `./` to make `-` a file name. |
| 2 → 3 | `cat ./--spaces\ in\ this\ filename--` | `ls -la` showed the name has spaces and starts with `--`, so `./` stops it looking like an option and `\ ` escapes each space so the shell keeps the name as one argument. |
| 3 → 4 | `ls -la inhere`, then `cat inhere/...Hiding-From-You` | The goal said the file is hidden in `inhere`, and plain `ls` skips names starting with a dot, so `ls -la` was needed to see its real name. |
| 4 → 5 | `file ./inhere/*`, then `cat ./inhere/-file07` | "The only human-readable file" means checking the type of each file, and `file` showed only `-file07` as ASCII text (the others were `data`). |
| 5 → 6 | `find inhere -type f -size 1033c ! -executable` | The goal gave three properties (size 1033 bytes, not executable, human-readable), and `find` can filter by size and permissions at once, which left one file. |
| 6 → 7 | `find / -type f -user bandit7 -group bandit6 -size 33c 2>/dev/null` | The file is "somewhere on the server" with a known owner, group and size, so I searched from `/` by those properties and hid "Permission denied" errors with `2>/dev/null`. |
| 7 → 8 | `grep "millionth" data.txt` | The password is next to the word "millionth", so `grep` prints only the line containing that word out of the whole huge file. |
| 8 → 9 | `sort data.txt \| uniq -u` | "The only line that occurs once" — `uniq` only compares neighbouring lines, so I sorted first to put duplicates together, then `-u` kept the unique one. |
| 9 → 10 | `strings data.txt \| grep "==="` | The file is mostly binary, so `strings` pulled out the readable text, and the goal said the password comes after several `=` signs. |
| 10 → 11 | `base64 -d data.txt` | The goal said the data is base64-encoded, so decoding it with `base64 -d` gave readable text. |
| 11 → 12 | `tr 'A-Za-z' 'N-ZA-Mn-za-m' < data.txt` | Letters were rotated by 13 positions (ROT13), so `tr` maps each letter 13 places back; applying ROT13 again undoes it. |
| 12 → 13 | `cd "$(mktemp -d)" && cp ~/data.txt . && xxd -r data.txt > file.bin`, then repeat `file`, rename with `mv` to `.gz`/`.bz2`, and unpack with `gzip -d` / `bzip2 -d` / `tar -xvf` (gzip → bzip2 → gzip → tar → tar → bzip2 → tar → gzip) | The file was a hexdump of a file compressed many times, so `xxd -r` turned it back into binary, `file` told me after every step which tool opens the next layer, and `mv` added the extension `gzip`/`bzip2` expect, until the result was ASCII text. |

## The script

`scripts/bandit.sh` connects me to one Bandit level. Call it with the level number:

```
./scripts/bandit.sh 5      # same as: ssh bandit5@bandit.labs.overthewire.org -p 2220
```

It replaces the one command from the table that I typed at every single level: the `ssh banditN@bandit.labs.overthewire.org -p 2220` connection, where only the number changes. The script builds the user name `bandit` + number and runs `ssh` with the host and port 2220. It stores no passwords — `ssh` asks for the password itself.

Why these three checks:
1. **Exactly one argument (`$#`)** — without a number the script cannot know which user to connect as, and extra arguments are probably a typo.
2. **The argument is a number (`[[ $level =~ ^[0-9]+$ ]]`)** — otherwise `./bandit.sh abc` would try to log in as `banditabc`, which does not exist.
3. **The number is in the range 0–12** — the levels I played; anything else would just fail at the password prompt.

Every refusal prints an error and the usage line to **standard error** (`>&2`) and exits with code **1**, because a refusal is an error, not a normal result. All variables are quoted, and the first lines are `#!/usr/bin/env bash` and `set -euo pipefail`.

## What did not work the first time

At level 2 → 3 I first typed `cat "spaces in this filename"` and got `No such file or directory` — `ls -la` showed the real name also has `--` at the start and end. Then I typed `cat ./--spaces in this filename--` without quotes, and `cat` gave four errors: for `./--spaces`, `in`, `this` and `filename--`. That error taught me that the shell splits words at spaces before `cat` even runs, so one file name became four arguments. Escaping every space (`./--spaces\ in\ this\ filename--`) kept it as one argument and worked.

(A similar mistake at level 3 → 4: I guessed `cat inhere/.hidden`, but the hidden file was really called `...Hiding-From-You` — I should read `ls -la` before guessing.)

## Evidence
- [evidence/script-run-level-5.txt](evidence/script-run-level-5.txt) — the script connecting as bandit5
- [evidence/script-run-no-argument.txt](evidence/script-run-no-argument.txt) — the refusal and its exit code
- [evidence/shellcheck-clean.txt](evidence/shellcheck-clean.txt) — ShellCheck with no findings
